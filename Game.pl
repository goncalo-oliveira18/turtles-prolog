:- ensure_loaded('./utils.pl').
:- ensure_loaded('./view.pl').
:- use_module(library(random)).

example :- display_game(([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], 'H'-'AI2', 2, 5, 5, 1,_,_,_,_, 'right', 0, _)).
example1 :- display_game(([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], 'H'-'AI2', 2, 5, 5, 1,_,_,_,_, 'left', 0, _)).
example2 :- display_game(([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], 'H'-'AI2', 2, 5, 5, 2,_,_,_,_, 'right', 0, _)).
example3 :- display_game(([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], 'H'-'AI2', 2, 5, 5, 2,_,_,_,_, 'left', 0, _)).

initial_pieces(N, Pieces) :- initial_pieces(N, [], Pieces).
initial_pieces(0, Result, Result).
initial_pieces(N, Pieces, Result) :-
    DecN is (N - 1),
    number_chars(N, NCodes),
    atom_chars(NStr, NCodes),
    initial_pieces(DecN, [NStr|Pieces], Result).

%GameConfig = (GameType, Length, Depth)
%GameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)
%View = 'right' or 'left'
initial_state((GameType,Length,Depth,Turtles), GameState) :- 
    CurrentPlayer = 1,
    initial_pieces(Turtles, PlayerOneAvailablePieces),
    initial_pieces(Turtles, PlayerTwoAvailablePieces),
    GameState = ([], GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, 'right', 0, []).  

%game_over(+GameState, -Winner).
game_over((_, _, _, _, _, _, _, _, PlayerOneScore, _, _, _, _), 1):- PlayerOneScore > 2.
game_over((_, _, _, _, _, _, _, _, _, PlayerTwoScore, _, _, _), 2):- PlayerTwoScore > 2.    

%display_game(+GameState)
display_game((Game, _,Length,Depth, _,CurrentPlayer,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore,View,Slice,_)):- 
    Slice > Length,
    getGameImg(Game, Length, _, Depth, CurrentPlayer, View, 0, GameImg),
    drawImage(GameImg),
    drawGameState(CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore).

display_game((Game, _,Length,Depth, _,CurrentPlayer,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore,View,Slice,_)):- 
    Slice < 1,
    getGameImg(Game, Length, _, Depth, CurrentPlayer, View, 0, GameImg),
    drawImage(GameImg),
    drawGameState(CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore).

display_game((Game, _, Length,Depth, _,CurrentPlayer,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore,View,Slice,_)):- 
    include(match_x(Slice), Game, FilteredGame),
    getGameImg(FilteredGame, Length, _, Depth, CurrentPlayer, View, Slice, GameImg),
    drawImage(GameImg),
    drawGameState(CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore).

% Match a single element if its X equals Slice
match_x(Slice, (X, _, _, _, _)) :- X =:= Slice.

% evaluate_valid_move/9
% Main function to determine the validity of a turtle's move based on the game rules.
%
% Parameters:
% - Game: Current state of the board as a list of tuples (X, Y, Z, Piece, Player).
% - TargetX, TargetZ: Coordinates of the target position where the turtle is moving.
% - MovingTurtle: The turtle to move, represented as a tuple (PieceX, PieceY, PieceZ, PieceChar, CurrentPlayer).
% - TargetWeight: The smallest weight greater than the moving turtle's weight at the target position 
%   (or 1000 if no such turtle exists, indicating the move is unrestricted by weight).
% - LandingHeight: The height at the target position where the moving turtle can land (0 if empty, -1 if invalid).
% - StackWeightAbove: The total weight of turtles stacked above the moving turtle in its original stack.
% - StackPiecesAbove: List of all turtles above the moving turtle in its original stack 
% - TargetStackPieces: The list of turtles in the target stack
%
% Recursively updates values for TargetWeight, LandingHeight, and StackWeightAbove during move evaluation.

evaluate_valid_move(Game, TargetX, TargetZ, (PieceX, PieceY, PieceZ, PieceChar, CurrentPlayer), TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle) :-
    evaluate_valid_move(Game, TargetX, TargetZ, (PieceX, PieceY, PieceZ, PieceChar, CurrentPlayer), 1000, 0, 0, [], [], 0, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).

% Base case: The end of the board list has been reached.
% - Finalize the values for TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces and FoundTurtle.
evaluate_valid_move([], _, _, _, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).

% Case 1: Current turtle in the stack has a weight smaller than the moving turtle's weight.
% - Update the accumulated weight of turtles above the moving turtle at its original position.
% - Add the current turtle to the list of StackPiecesAbove.
evaluate_valid_move([(PieceX, BoardPieceY, PieceZ, BoardPiece, BoardPiecePlayer) | BoardPiecesT], TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle):-
    char_to_int(BoardPiece, BoardPieceWeight),
    char_to_int(Piece, PieceWeight),
    BoardPieceWeight < PieceWeight,  % Current turtle has a smaller weight.
    NewStackWeightAboveAcc is StackWeightAboveAcc + BoardPieceWeight, %Update weight above,
    !,
    evaluate_valid_move(BoardPiecesT, TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, NewStackWeightAboveAcc, [(PieceX, BoardPieceY, PieceZ, BoardPiece, BoardPiecePlayer) | StackPiecesAboveAcc], TargetStackPiecesAcc, CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).

% Case 2: Found turtle whose move is being evaluated
evaluate_valid_move([(PieceX, PieceY, PieceZ, Piece, CurrentPlayer) | BoardPiecesT], TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, _ ,TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle):-
    !,
    evaluate_valid_move(BoardPiecesT, TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, 1, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).

% Case 3: Current turtle in the stack has a weight greater than the moving turtle's weight.
% - Update TargetWeight and LandingHeight if the weight is smaller than the current TargetWeight.
% - Add the current turtle to the TargetStackPieces.
evaluate_valid_move([(TargetX, BoardPieceY, TargetZ, BoardPiece, BoardPiecePlayer) | BoardPiecesT], TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, _, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle):-
    char_to_int(BoardPiece, BoardPieceWeight),
    char_to_int(Piece, PieceWeight),
    BoardPieceWeight > PieceWeight,  % Current turtle has a greater weight.
    BoardPieceWeight < CurrentTargetWeight,  % Update if it is smaller than the current minimum.
    !,
    evaluate_valid_move(BoardPiecesT, TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), BoardPieceWeight, BoardPieceY, StackWeightAboveAcc, StackPiecesAboveAcc, [(TargetX, BoardPieceY, TargetZ, BoardPiece, BoardPiecePlayer) | TargetStackPiecesAcc], CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).


% Case 4: The target position is occupied but no valid move is possible.
% - Add the current turtle to TargetStackPieces without updating weights.
evaluate_valid_move([(TargetX,BoardPieceY, TargetZ, BoardPiece, BoardPiecePlayer)| BoardPiecesT], TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle):-
    !,
    evaluate_valid_move(BoardPiecesT, TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, [(TargetX, BoardPieceY, TargetZ, BoardPiece, BoardPiecePlayer) | TargetStackPiecesAcc], CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).

% Case 5: Skip the current turtle if it doesn't meet any conditions.
% - Continue processing the rest of the board without updating the state.
evaluate_valid_move([_ | BoardPiecesT], TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle):-
    !,
    evaluate_valid_move(BoardPiecesT, TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, CurrentFoundTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).


% remove_pieces/3
% Removes a list of pieces from the current game state.
%
% Parameters:
% - PiecesToRemove: List of pieces to be removed, each represented as (X, H, Z, P, Player).
%   - X: X-coordinate of the piece.
%   - H: Height of the piece.
%   - Z: Z-coordinate of the piece.
%   - P: Piece identifier.
%   - Player: The player to whom the piece belongs.
% - Game: The current state of the game, represented as a list of pieces.
% - UpdatedGame: The resulting game state after removing the specified pieces.
%
% Base case: If there are no more pieces to remove, return the current game state unchanged.
remove_pieces([], Game, Game).

% Recursive case: Remove pieces one by one from the game state.
remove_pieces([(X, H, Z, P, Player) | Rest], Game, UpdatedGame) :-
    % Remove the current piece from the game.
    select((X, H, Z, P, Player), Game, TempGame),
    % Recursively process the rest of the pieces.
    remove_pieces(Rest, TempGame, UpdatedGame).


% update_stack_positions/7
% Moves a stack of pieces to a new position with updated heights based on the new base height.
%
% Parameters:
% - PiecesToMove: List of pieces to move, each represented as (_, OldHeight, _, Piece, Player).
%   - OldHeight: Original height of the piece.
%   - Piece: Piece identifier.
%   - Player: The player to whom the piece belongs.
% - NewX, NewZ: Coordinates of the new position where the pieces should be moved.
% - NewHeight: New height of the base piece where the stack starts.
% - BaseHeight: Original height of the base piece before moving.
% - Game: The current game state before adding the pieces.
% - FinalGame: The resulting game state after adding the pieces with updated positions and heights.
%

% Base case: If there are no more pieces to move, return the current game state unchanged.
update_stack_positions([], _, _, _, _, Game, Game).

% Recursive case: Move each piece to the new position with an updated height.
update_stack_positions([(_, OldY, _, Piece, Player) | Rest], 
                       NewX, NewZ, NewHeight, BaseHeight, Game, FinalGame) :-
    % Calculate the new height for the piece based on its original height and the base height.
    AdjustedHeight is NewHeight + OldY - BaseHeight,
    % Add the piece to the new position with its adjusted height.
    append(Game, [(NewX, AdjustedHeight, NewZ, Piece, Player)], UpdatedGame),

    % Recursively process the remaining pieces in the stack.
    update_stack_positions(Rest, NewX, NewZ, NewHeight, BaseHeight, UpdatedGame, FinalGame).

% Auxiliary function to find the piece immediately above a given height and collect information about pieces above.
%
% Parameters:
% - Stack: List of pieces at the target position, represented as tuples (X, Y, Z, Piece, Player).
% - Height: The reference height to compare against.
% - AbovePiece: The piece located immediately above the specified Height, if found.
% - SumWeight: Total weight of all pieces above the specified Height, including AbovePiece.
% - OtherAbovePieces: List of pieces above the specified Height, excluding AbovePiece.
%
% Behavior:
% - Iterates through the Stack to identify the piece directly above the Height.
% - Calculates the cumulative weight (`SumWeight`) of all pieces above the Height.
% - Collects all pieces above the Height, except for `AbovePiece`, in `OtherAbovePieces`.
%
% Base case: When the Stack is empty, returns the accumulated weight and list of other pieces.
find_immediate_above(Stack, Height, AbovePiece, SumWeight, OtherAbovePieces) :-
    find_immediate_above(Stack, Height, AbovePiece, 0, [], SumWeight, OtherAbovePieces).

% Base case: Empty stack. Return accumulated results.
find_immediate_above([], _, _, SumWeight, OtherAbovePieces, SumWeight, OtherAbovePieces).

% Case 1: Found the piece immediately above the specified height.
find_immediate_above([(X, Y, Z, P, Player) | Rest], Height, (X, Y, Z, P, Player), SumWeightAcc, OtherAbovePiecesAcc, SumWeight, OtherAbovePieces) :-
    Y =:= Height + 1, !,  % Found the piece directly above the given height.
    char_to_int(P, PWeight),  % Convert piece to its weight.
    NewSumWeightAcc is SumWeightAcc + PWeight,  % Update weight sum.
    % Continue searching without adding this piece to OtherAbovePieces.
    find_immediate_above(Rest, Height, (X, Y, Z, P, Player), NewSumWeightAcc, OtherAbovePiecesAcc, SumWeight, OtherAbovePieces).

% Case 2: Piece is above the height but not the immediate one.
find_immediate_above([(X, Y, Z, P, Player) | Rest], Height, AbovePiece, SumWeightAcc, OtherAbovePiecesAcc, SumWeight, OtherAbovePieces) :-
    Y > Height, !,  % Piece is above the given height.
    char_to_int(P, PWeight),  % Convert piece to weight.
    NewSumWeightAcc is SumWeightAcc + PWeight,  % Update cumulative weight.
    % Add the piece to OtherAbovePieces since it's not the immediate one.
    NewOtherAbovePiecesAcc = [(X, Y, Z, P, Player) | OtherAbovePiecesAcc],
    find_immediate_above(Rest, Height, AbovePiece, NewSumWeightAcc, NewOtherAbovePiecesAcc, SumWeight, OtherAbovePieces).

% Case 3: Piece is below or at the same height. Skip it.
find_immediate_above([_ | Rest], Height, AbovePiece, SumWeightAcc, OtherAbovePiecesAcc, SumWeight, OtherAbovePieces) :-
    find_immediate_above(Rest, Height, AbovePiece, SumWeightAcc, OtherAbovePiecesAcc, SumWeight, OtherAbovePieces).  % Continue searching.


% append_pieces/5
% Appends the extracted pieces to the appropriate player's available pieces list based on the player of the piece.
%
% Parameters:
% - StackPiecesAbove: List of tuples representing stacked pieces above the current turtle.
% - PlayerOneAvailablePieces: List of pieces currently available to Player 1.
% - PlayerTwoAvailablePieces: List of pieces currently available to Player 2.
% - NewPlayerOneAvailablePieces: Resulting list of available pieces for Player 1 after appending.
% - NewPlayerTwoAvailablePieces: Resulting list of available pieces for Player 2 after appending.
%

append_pieces(StackPiecesAbove, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces) :-
    append_to_player(StackPiecesAbove, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces).

% append_to_player/5
% Appends each piece to the appropriate player's available pieces list based on the player's number (1 or 2).
append_to_player([], PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneAvailablePieces, PlayerTwoAvailablePieces). % Base case: no pieces left to append.
append_to_player([(_,_,_,Piece,1) | Rest], PlayerOneAvailablePieces, PlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces) :-
    append(PlayerOneAvailablePieces, [Piece], UpdatedPlayerOneAvailablePieces),
    append_to_player(Rest, UpdatedPlayerOneAvailablePieces, PlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces). % Player 1's piece.
    
append_to_player([(_,_,_,Piece,2) | Rest], PlayerOneAvailablePieces, PlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces) :-
    append(PlayerTwoAvailablePieces, [Piece], UpdatedPlayerTwoAvailablePieces),
    append_to_player(Rest, PlayerOneAvailablePieces, UpdatedPlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces). % Player 2's piece.



% Wrapper: Calculates the score for a player and collects opponent's available pieces.
% This predicate initializes accumulators for scores and collected pieces, simplifying the recursive call.
% Parameters:
% - LeavingPieces: List of pieces leaving the board, each represented as (X, Y, Z, Piece, Player).
% - PlayerFinishLine: The finish line being evaluated (1 for Player 1's Finish Line, 2 for Player 2's Finish Line).
% - PlayerScore: The final score for the player after evaluation.
% - OpponentAvailablePieces: The list of opponent pieces that crossed the evaluated finish line.
score_and_collect_pieces(LeavingPieces, PlayerFinishLine, PlayerScore, OpponentAvailablePieces) :-
    score_and_collect_pieces(LeavingPieces, PlayerFinishLine, 0, [], PlayerScore, OpponentAvailablePieces).

% Base case: When no pieces are left to evaluate, return the accumulated score and opponent pieces.
score_and_collect_pieces([], _, PlayerScore, OpponentAvailablePieces, PlayerScore, OpponentAvailablePieces).

% Case: A piece from Player 1 crosses Player 1's Finish Line.
% Increment Player 1's score and continue recursion.
score_and_collect_pieces([(_, _, _, _, 1) | Rest], 1, PlayerScoreAcc, OpponentAvailablePiecesAcc, PlayerScore, OpponentAvailablePieces) :-
    NextPlayerScoreAcc is PlayerScoreAcc + 1,
    score_and_collect_pieces(Rest, 1, NextPlayerScoreAcc, OpponentAvailablePiecesAcc, PlayerScore, OpponentAvailablePieces).

% Case: A piece from Player 2 crosses Player 1's Finish Line.
% Add the piece to the opponent's available pieces list and continue recursion.
score_and_collect_pieces([(_, _, _, P, 2) | Rest], 1, PlayerScoreAcc, OpponentAvailablePiecesAcc, PlayerScore, OpponentAvailablePieces) :-
    score_and_collect_pieces(Rest, 1, PlayerScoreAcc, [P | OpponentAvailablePiecesAcc], PlayerScore, OpponentAvailablePieces).

% Case: A piece from Player 2 crosses Player 2's Finish Line.
% Increment Player 2's score and continue recursion.
score_and_collect_pieces([(_, _, _, _, 2) | Rest], 2, PlayerScoreAcc, OpponentAvailablePiecesAcc, PlayerScore, OpponentAvailablePieces) :-
    NextPlayerScoreAcc is PlayerScoreAcc + 1,
    score_and_collect_pieces(Rest, 2, NextPlayerScoreAcc, OpponentAvailablePiecesAcc, PlayerScore, OpponentAvailablePieces).

% Case: A piece from Player 1 crosses Player 2's Finish Line.
% Add the piece to the opponent's available pieces list and continue recursion.
score_and_collect_pieces([(_, _, _, P, 1) | Rest], 2, PlayerScoreAcc, OpponentAvailablePiecesAcc, PlayerScore, OpponentAvailablePieces) :-
    score_and_collect_pieces(Rest, 2, PlayerScoreAcc, [P | OpponentAvailablePiecesAcc], PlayerScore, OpponentAvailablePieces).

% switch_player/2
% Switches the player based on the current player.
% Parameters:
% - CurrentPlayer: The current player (1 or 2).
% - NextPlayer: The player who will take the turn next (1 or 2).
switch_player(1, 2).  % If it's Player 1's turn, switch to Player 2
switch_player(2, 1).  % If it's Player 2's turn, switch to Player 1


% undoes_last_moves/3
% Checks if the NewGame state is equivalent to the OldGame state, meaning that
% no irreversible changes were made by the new moves.
% Parameters:
% - OldGame: The game state before the new moves.
% - NewGame: The game state after the new moves.
undoes_last_moves(OldGame, NewGame) :-
    % Ensure OldGame is not empty
    OldGame \= [],
    % Verify that OldGame and NewGame have the same length
    length(OldGame, Length),
    length(NewGame, Length),
    % Verify that all pieces in NewGame are present in OldGame
    all_pieces_in_old_game(NewGame, OldGame).

% all_pieces_in_old_game/2
% Checks if all pieces in NewGame are present in OldGame.
% Parameters:
% - NewGame: The new game state.
% - OldGame: The original game state.
all_pieces_in_old_game([], _).  % Base case: An empty NewGame always satisfies the condition.
all_pieces_in_old_game([Piece | Rest], OldGame) :-
    % Ensure the current piece exists in OldGame
    member(Piece, OldGame),
    % Recur to check the rest of the pieces
    all_pieces_in_old_game(Rest, OldGame).



% Case when the piece is not yet on the board for Player 1 and there are no pieces to move in the target position
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((0, 0, 0, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 'direct'),
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 2, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-
    % Ensure the piece is available for Player 1 and not already placed on the board
    member(Piece, PlayerOneAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is 1,

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 1), _, LandingHeight, _, _, TargetStackPieces,0),
    NewHeight is LandingHeight + 1,

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),

    % Add the turtle to the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 1) | Game],
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    select(Piece, PlayerOneAvailablePieces, NewPlayerOneAvailablePieces).

% Case when the piece is not yet on the board for Player 1 but the desired position isn't empty
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((0, 0, 0, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 'direct'),
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 2, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-
    % Ensure the piece is available for Player 1 and not already placed on the board
    member(Piece, PlayerOneAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is 1,

    char_to_int(Piece, PieceWeight),

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 1), _, LandingHeight, _, _, TargetStackPieces, 0),
    NewHeight is LandingHeight + 1,

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, TargetStackWeightAbove, AbovePieces),
    %Case when AbovePiece is initialized (there are pieces to move in the target position)
    nonvar(AbovePiece),
    AbovePiece = (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer),
    TargetStackWeightAbove =< PieceWeight,
    NewNextPieceX is NewX,
    NewNextPieceZ is NewZ + 1,

    chained_move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
            ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
            (GameWithMovement, _, Length, Depth, Turtles, _, RecursiveNewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _), AbovePieces),

    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 1) | GameWithMovement],
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    select(Piece, RecursiveNewPlayerOneAvailablePieces, NewPlayerOneAvailablePieces).


% Case when there are no pieces to move in the target position (Move Left)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 1, Z > 0, X =< Length, Z =< Depth,
    NewX is X - 1, 

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, Z, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], NewX, Z, NewHeight, Y, UpdatedGame, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    switch_player(CurrentPlayer, NextPlayer).


% Case when there are no pieces to move in the target position (Move Right)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 0, X < Length, Z =< Depth,
    NewX is X + 1,

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, Z, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], NewX, Z, NewHeight, Y, UpdatedGame, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    switch_player(CurrentPlayer, NextPlayer).


% Case when there are no pieces to move in the target position (Move Backwards)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 1, X =< Length, Z =< Depth,
    NewZ is Z - 1,

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, X, NewZ, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, UpdatedGame, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    switch_player(CurrentPlayer, NextPlayer).


% Case when there are no pieces to move in the target position (Move Forward)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 0, X =< Length, Z < Depth,
    NewZ is Z + 1,

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, X, NewZ, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, UpdatedGame, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    switch_player(CurrentPlayer, NextPlayer).

% Case when target position isn't empty and in the target position there are pieces to move (Move Left)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 0, X < Length, Z =< Depth,
    NewX is X + 1,

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, Z, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], NewX, Z, NewHeight, Y, UpdatedGame, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    switch_player(CurrentPlayer, NextPlayer).


% Case when there are no pieces to move in the target position (Move Backwards)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 1, X =< Length, Z =< Depth,
    NewZ is Z - 1,

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, X, NewZ, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, UpdatedGame, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    switch_player(CurrentPlayer, NextPlayer).


% Case when there are no pieces to move in the target position (Move Forward)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 0, X =< Length, Z < Depth,
    NewZ is Z + 1,

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, X, NewZ, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, UpdatedGame, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    switch_player(CurrentPlayer, NextPlayer).

% Case when target position isn't empty and in the target position there are pieces to move (Move Left)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 1, Z > 0, X =< Length, Z =< Depth,
    NewX is X - 1,
   
    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, Z, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, TargetStackWeightAbove, AbovePieces),
    %Case when AbovePiece is initialized (there are pieces to move in the target position)
    nonvar(AbovePiece),
    AbovePiece = (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer),
    TargetStackWeightAbove =< PieceWeight,
    NewNextPieceX is (NewX - X) + NewX,
    NewNextPieceZ is Z,
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], NewX, Z, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).


% Case when target position isn't empty and in the target position there are pieces to move (Move Right)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 0, X < Length, Z =< Depth,
    NewX is X + 1, 

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, Z, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, TargetStackWeightAbove, AbovePieces),
    %Case when AbovePiece is initialized (there are pieces to move in the target position)
    nonvar(AbovePiece),
    AbovePiece = (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer),
    TargetStackWeightAbove =< PieceWeight,
    NewNextPieceX is (NewX - X) + NewX,
    NewNextPieceZ is Z,
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], NewX, Z, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).


% Case when target position isn't empty and in the target position there are pieces to move (Move Backwards)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 1, X =< Length, Z =< Depth,
    NewZ is Z - 1,

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, X, NewZ, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, TargetStackWeightAbove, AbovePieces),
    %Case when AbovePiece is initialized (there are pieces to move in the target position)
    nonvar(AbovePiece),
    AbovePiece = (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer),
    TargetStackWeightAbove =< PieceWeight,
    NewNextPieceX is X,
    NewNextPieceZ is (NewZ - Z) + NewZ,
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).


% Case when target position isn't empty and in the target position there are pieces to move (Move Forward)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-

    % Check if the piece is present at the current position
    member((X, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, Z > 0, X =< Length, Z < Depth,
    NewZ is Z + 1, 

    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, X, NewZ, (X, Y, Z, Piece, CurrentPlayer), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),

    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, TargetStackWeightAbove, AbovePieces),
    %Case when AbovePiece is initialized (there are pieces to move in the target position)
    nonvar(AbovePiece),
    AbovePiece = (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer),
    TargetStackWeightAbove =< PieceWeight,
    NewNextPieceX is X,
    NewNextPieceZ is (NewZ - Z) + NewZ,
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).

% Case when the turtle is leaving the board but not scoring (Moving Left)
% Can only be called in a chain reaction
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :- 
    % Find the current position of the turtle in the Game state
    member((1, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    Z > 0, Z =< Depth,
    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, 0, Z, (1, Y, Z, Piece, CurrentPlayer), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,

    % Remove all stacked pieces from the game
    remove_pieces([(1, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    % Add all the stacked turtles to the AvailablePieces
    append_pieces([(1, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], PlayerOneAvailablePieces, PlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces),
    % Switch to the next player
    switch_player(CurrentPlayer, NextPlayer).


% Case when the turtle is leaving the board but not scoring (Moving Right)
% Can only be called in a chain reaction
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((Length, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :- 
    % Find the current position of the turtle in the Game state
    member((Length, Y, Z, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    Z > 0, Z =< Depth,
    NewX is Length + 1,
    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, Z, (Length, Y, Z, Piece, CurrentPlayer), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,

    % Remove all stacked pieces from the game
    remove_pieces([(Length, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], Game, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),

    % Add all the stacked turtles to the AvailablePieces
    append_pieces([(Length, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], PlayerOneAvailablePieces, PlayerTwoAvailablePieces, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces),
    % Switch to the next player
    switch_player(CurrentPlayer, NextPlayer).

% Case when the turtle is crossing Player One's Finish Line (Z == Depth, NewX == X, NewZ == Z + 1)
% If the move is direct, Current Player must be Player One
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
      ((X, Y, Depth, Piece, 1)-(X, NewHeight, NewZ, Piece, 1), 'direct'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, PlayerTwoScore, View, 0, Game)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, Depth, Piece, 1), Game),

    % Ensure the move is within the board boundaries
    X > 0, X =< Length,
    
    % Cross Player One's Finish Line
    NewZ is Depth + 1,
  
    % Evaluate the move validity
    char_to_int(Piece, PieceWeight),
    evaluate_valid_move(Game, X, NewZ, (X, Y, Depth, Piece, 1), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Depth, Piece, 1) | StackPiecesAbove], Game, UpdatedGame),

    % Combine leaving pieces
    LeavingPieces = [(X, Y, Depth, Piece, 1) | StackPiecesAbove],

    % Count scores for each player
    score_and_collect_pieces(LeavingPieces, 1, PlayerOneIncrement, PlayerTwoAvailablePiecesIncrement),

    % Update scores
    NewPlayerOneScore is PlayerOneScore + PlayerOneIncrement,
    append(PlayerTwoAvailablePieces, PlayerTwoAvailablePiecesIncrement, NewPlayerTwoAvailablePieces),

    % Final updated game state
    NewGame = UpdatedGame,
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame).


% Case when the turtle is crossing Player One's Finish Line (Z == Depth, NewX == X, NewZ == Z + 1)
% If the move is chained, Current Player can be anyone
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
      ((X, Y, Depth, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, PlayerTwoScore, View, 0, Game)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, Depth, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, X =< Length,
    
    % Cross Player One's Finish Line
    NewZ is Depth + 1,
  
    % Evaluate the move validity
    char_to_int(Piece, PieceWeight),
    evaluate_valid_move(Game, X, NewZ, (X, Y, Depth, Piece, CurrentPlayer), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Depth, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    % Combine leaving pieces
    LeavingPieces = [(X, Y, Depth, Piece, CurrentPlayer) | StackPiecesAbove],

    % Count scores for each player
    score_and_collect_pieces(LeavingPieces, 1, PlayerOneIncrement, PlayerTwoAvailablePiecesIncrement),

    % Update scores
    NewPlayerOneScore is PlayerOneScore + PlayerOneIncrement,
    append(PlayerTwoAvailablePieces, PlayerTwoAvailablePiecesIncrement, NewPlayerTwoAvailablePieces),

    % Final updated game state
    NewGame = UpdatedGame,
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).

% Case when the turtle is crossing Player Two's Finish Line (Z == 1 && NewZ == 0 && NewX == X)
% If the move is direct, Current Player must be Player Two
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
      ((X, Y, 1, Piece, 2)-(X, NewHeight, 0, Piece, 2), 'direct'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 1, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, 1, Piece, 2), Game),

    % Ensure the move is within the board boundaries
    X > 0, X =< Length,
    % Evaluate the move validity
    char_to_int(Piece, PieceWeight),
    evaluate_valid_move(Game, X, 0, (X, Y, 1, Piece, 2), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, 1, Piece, 2) | StackPiecesAbove], Game, UpdatedGame),

    % Combine leaving pieces
    LeavingPieces = [(X, Y, 1, Piece, 2) | StackPiecesAbove],

    % Count scores for each player
    score_and_collect_pieces(LeavingPieces, 2, PlayerTwoIncrement, PlayerOneAvailablePiecesIncrement),

    % Update scores
    NewPlayerTwoScore is PlayerTwoScore + PlayerTwoIncrement,
    append(PlayerOneAvailablePieces, PlayerOneAvailablePiecesIncrement, NewPlayerOneAvailablePieces),

    % Final updated game state
    NewGame = UpdatedGame,
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame).

% Case when the turtle is crossing Player Two's Finish Line (Z == 1 && NewZ == 0 && NewX = X)
% If the move is chained, Current Player can be anyone
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
      ((X, Y, 1, Piece, CurrentPlayer)-(X, NewHeight, 0, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, 1, Piece, CurrentPlayer), Game),

    % Ensure the move is within the board boundaries
    X > 0, X =< Length,

    % Evaluate the move validity
    char_to_int(Piece, PieceWeight),
    evaluate_valid_move(Game, X, 0, (X, Y, 1, Piece, CurrentPlayer), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, 1, Piece, CurrentPlayer) | StackPiecesAbove], Game, UpdatedGame),

    % Combine leaving pieces
    LeavingPieces = [(X, Y, 1, Piece, CurrentPlayer) | StackPiecesAbove],

    % Count scores for each player
    score_and_collect_pieces(LeavingPieces, 2, PlayerTwoIncrement, PlayerOneAvailablePiecesIncrement),

    % Update scores
    NewPlayerTwoScore is PlayerTwoScore + PlayerTwoIncrement,
    append(PlayerOneAvailablePieces, PlayerOneAvailablePiecesIncrement, NewPlayerOneAvailablePieces),

    % Final updated game state
    NewGame = UpdatedGame,
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).



% Case when the piece is not yet on the board for Player 2 and the desired position is empty
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((0, 0, 0, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 'direct'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, Game)) :-
    % Ensure the piece is available for Player 2 and not already placed on the board
    member(Piece, PlayerTwoAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is Depth,

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 2), _, LandingHeight, _, _, TargetStackPieces,0),
    NewHeight is LandingHeight + 1,

    find_immediate_above(TargetStackPieces, LandingHeight, AbovePiece, _, _),
    %Case when AbovePiece isn't initialized (there is no immediate above piece)
    var(AbovePiece),
    
    % Add the turtle to the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 2) | Game],
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    select(Piece, PlayerTwoAvailablePieces, NewPlayerTwoAvailablePieces).

% Case when the piece is not yet on the board for Player 2 but the desired position isn't empty
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, OldGame), 
     ((0, 0, 0, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 'direct'),
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 1, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, Game)) :-
    % Ensure the piece is available for Player 2 and not already placed on the board
    member(Piece, PlayerTwoAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is Depth,

    char_to_int(Piece, PieceWeight),

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 2), _, LandingHeight, _, _, TargetStackPieces, 0),
    NewHeight is LandingHeight + 1,

    find_immediate_above(TargetStackPieces, LandingHeight,AbovePiece, TargetStackWeightAbove, AbovePieces),
    %Case when AbovePiece is initialized (there are pieces to move in the target position)
    nonvar(AbovePiece),
    AbovePiece = (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer),
    TargetStackWeightAbove =< PieceWeight,
    NewNextPieceX is NewX,
    NewNextPieceZ is NewZ - 1,
     chained_move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
            ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
            (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, RecursiveNewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _), AbovePieces),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 2) | GameWithMovement],
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    select(Piece, RecursiveNewPlayerTwoAvailablePieces, NewPlayerTwoAvailablePieces).
    
% chained_move/4
% Handles chained moves in the game, attempting to execute a move and, if it fails, removing and appending pieces.
% Parameters:
% - (UpdatedGame, PlayerType-NextPlayerType, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, _):
%   The current state of the game, including the board configuration, players, scores, and available pieces.
% - ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'):
%   The move to attempt, including the starting and target positions, the piece being moved, and the move type ('chained').
% - (GameWithMovement, _, Length, Depth, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _):
%   The resulting game state after the move is executed (or after pieces are removed and appended if the move fails).
% - AbovePieces:
%   Pieces stacked above the target piece, which may need to be removed and appended if the move fails.

% Case 1: Move succeeds
% Attempts to execute the move. If successful, updates the game state and exits without removing or appending pieces.
chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, _, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, _), 
     ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
     (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _),
     _) :-
    % Attempt recursive move
    move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
         ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
         (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, _)).

% Case 2: Move fails
% Handles the failure case where the move cannot be executed. Instead, removes the involved pieces and adds them to available pieces.
chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, _, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, _), 
     ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
     (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, _),
     AbovePieces) :-
    % Recursive move fails; remove the next piece and above pieces and add them to available pieces
    \+ move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (_, _, _, _, _, _, _, _, _, _, _, _, _)),

    % Remove and append pieces to handle the failure case
    remove_pieces([(NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer) | AbovePieces], UpdatedGame, GameWithMovement),
    append_pieces([(NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer) | AbovePieces], 
                  PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 
                  NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces).

    
% valid_moves/2
% Finds all valid moves for the current player and saves them in a list.
% Parameters:
% - GameState: Current game state as a tuple.
% - ListOfMoves: List of all possible moves.
valid_moves(GameState, ListOfMoves) :-
    GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _),
    % Use findall to collect all valid moves
    findall(
        ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer), 'direct'),
        move(GameState, ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer), 'direct'), _),
        ListOfMoves
    ).

% Prompt the user until a valid option is entered, only checks first letter
% read_valid_option_first_char(ValidOptions, Prompt, SelectedOption)
% - ValidOptions: Only lower case single letters, ex.: ['a','b'].
read_valid_option_first_char(ValidOptions, Prompt, SelectedOption) :-
    repeat,
    write(Prompt),
    get_char(Input),
    skip_line,
    char_to_lower(Input, Option),
    if_then_else(
        member(Option, ValidOptions),
        (nth1(SelectedOption, ValidOptions, Option), !),
        (write('Option not valid. Please try again.'), nl, fail)
    ).

% Prompt the user until a valid number (1-99) is entered
% read_valid_number(Prompt, SelectedNumber)
read_valid_number(Min, Max, Prompt, SelectedNumber) :-
    repeat,
    write(Prompt),
    read_line(InputCodes),
    or(
        (catch(number_codes(Number, InputCodes), _, false), valid_number(Min, Max, Number) -> SelectedNumber = Number, !),
        (write('Number not valid. Please enter a number between '), write(Min), write(' and '), write(Max), write('.'), nl, fail)
    ).

% Validate that the number is in the range Min to Max
valid_number(Min, Max, Number) :-
    integer(Number),
    Number >= Min,
    Number =< Max.

% Converts a single letter char to lower case
% char_to_lower(Char, Lower case char)
char_to_lower(Char, Char) :- 
    char_code('a', A),
    char_code(Char, Code),
    char_code('z', Z),
    A =< Code,
    Code =< Z, !.

char_to_lower(Char, Lower) :-
    char_code('a', LowerA),
    char_code('A', A),
    char_code(Char, Code),
    char_code('Z', Z),
    A =< Code,
    Code =< Z,
    LowerCode is (Code - A + LowerA),
    char_code(Lower, LowerCode), !.

char_to_lower(Char, Char).

play :-
    getMainMenuImg(Img),
    drawImage(Img),
    read_valid_option_first_char(['p','h','q'], 'What do you want to do?: ', Option),
    player_menu_1(Option), !.

player_menu_1(3) :- !.
player_menu_1(2) :-
    getRulesImg(Img),
    drawImage(Img),
    write('Press ENTER to go back to main menu: '),
    skip_line,
    !, play.
player_menu_1(1) :-
    getPlayerMenuImg('1', Img),
    drawImage(Img),
    read_valid_option_first_char(['h','c'], 'Choose player 1: ', Option),
    player_menu_2(Option), !.

player_menu_2(2) :- 
    read_valid_option_first_char(['1','2','3'], 'Choose player 1 dificulty level (1 - 3): ', Option),
    Player1 is (Option + 2),
    player_menu_2(Player1), !.

player_menu_2(Player1) :-
    getPlayerMenuImg('2', Img),
    drawImage(Img),
    read_valid_option_first_char(['h','c'], 'Choose player 2: ', Option),
    board_menu(Player1, Option, (2-4), 5), !.

board_menu(Player1, 2, Size, Turtles) :-
    read_valid_option_first_char(['1','2','3'], 'Choose player 2 dificulty level (1 - 3): ', Option),
    Player2 is (Option + 2),
    board_menu(Player1, Player2, Size, Turtles), !.

board_menu(Player1, Player2, Size, Turtles) :-
    getBoardMenuImg(Player1, Player2, Size, Turtles, Img),
    drawImage(Img),
    read_valid_option_first_char(['s','b','t'], 'What do you want to do?: ', Option), !,
    start_game(Player1, Player2, Size, Turtles, Option).

set_board_size(Player1, Player2, (Length-Depth), Turtles) :-
    number_chars(Length, LengthCodes),
    atom_chars(LengthStr, LengthCodes),
    atom_concat('Set board length (left to right) (current = ', LengthStr, TempStr1),
    atom_concat(TempStr1, '): ', LengthPrompt),
    number_chars(Depth, DepthCodes),
    atom_chars(DepthStr, DepthCodes),
    atom_concat('Set board depth (front to back) (current = ', DepthStr, TempStr2),
    atom_concat(TempStr2, '): ', DepthPrompt),
    read_valid_number(1, 99, LengthPrompt, NewLength),
    read_valid_number(1, 99, DepthPrompt, NewDepth), !,
    board_menu(Player1, Player2, (NewLength-NewDepth), Turtles).

set_turtles_number(Player1, Player2, Size, Turtles) :-
    number_chars(Turtles, TurtlesCodes),
    atom_chars(TurtlesStr, TurtlesCodes),
    atom_concat('Set the number of turtles that each player has (current = ', TurtlesStr, TempStr1),
    atom_concat(TempStr1, '): ', TurtlesPrompt),
    read_valid_number(3, 99, TurtlesPrompt, NewTurtles), !,
    board_menu(Player1, Player2, Size, NewTurtles).

start_game(Player1, Player2, Size, Turtles, 3) :- set_turtles_number(Player1, Player2, Size, Turtles).
start_game(Player1, Player2, Size, Turtles, 2) :- set_board_size(Player1, Player2, Size, Turtles).
start_game(Player1, Player2, (Length-Depth), Turtles, 1) :-
    get_player_type_string(Player1, Player1Str),
    get_player_type_string(Player2, Player2Str),
    GameConfig = (Player1Str-Player2Str, Length, Depth, Turtles),
    initial_state(GameConfig, GameState),
    display_game(GameState), !,
    game_cycle(GameState).

% Converts the player type index to a string of the type
% - 1 = H, 3 = AI1, 4 = AI2, 5 = AI3
get_player_type_string(1, 'H').
get_player_type_string(3, 'AI1').
get_player_type_string(4, 'AI2').
get_player_type_string(5, 'AI3').

game_cycle(GameState):-
    game_over(GameState, Winner), !,
    write('Winner: '), write(Winner), nl.

game_cycle(GameState):-
    level(GameState, Level),
    choose_move(GameState,Level, Move),
    move(GameState, Move, NewGameState),
    display_game(NewGameState), !,
    game_cycle(NewGameState).

% choose_move/3
% Allows the player to choose a move from valid moves.
% Parameters:
% - GameState: Current game state as a tuple.
% - Level: Used for AI levels).
% - Move: The move chosen by the player.
choose_move(GameState, _, Move) :-
    is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),

    select_view_or_move(GameState, ListOfMoves, Move).

choose_move(GameState, 1, Move) :-
    \+is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),
    random_select(Move, ListOfMoves, _),
    display_AI_move(Move, GameState).

choose_move(GameState, 2, BestMove) :-
    \+is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),

    % Evaluate each move and select the best one
    findall(Value-Move,
            (member(Move, ListOfMoves),
             move(GameState, Move, NewGameState),
             GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _),
             value(NewGameState, CurrentPlayer, Value)),
            MovesWithValues),

    % Sort moves by value and select the best move
    keysort(MovesWithValues, SortedMoves),
    reverse(SortedMoves, [_-BestMove|_]),
    display_AI_move(BestMove, GameState).

choose_move(GameState, 3, BestMove) :-
    \+is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),
    minimax(GameState, ListOfMoves, 3, true, Value-BestMove),
    display_AI_move(BestMove, GameState).


% Base case: if depth is 0 or node is terminal, return heuristic value
minimax(GameState, _, 0, _, Value-none) :-
    GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _),
    switch_player(CurrentPlayer, Player),
    value(GameState, Player, Value), !.
minimax(GameState, [], _, _, Value-none) :-
    GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _),
    switch_player(CurrentPlayer, Player),
    value(GameState, Player, Value), !.

% Recursive case: maximizing player
minimax(GameState, ListOfMoves, Depth, true, MoveWithValue) :-
    Depth > 0,
    NewDepth is Depth - 1,
    findall(V-Move, (
        member(Move, ListOfMoves),
        move(GameState, Move, NewGameState),
        valid_moves(NewGameState, Moves),
        minimax(NewGameState, Moves, NewDepth, false, V-_)
    ), MovesWithValues),
    maxlist_pairs(MovesWithValues, MoveWithValue).

% Recursive case: minimizing player
minimax(GameState, ListOfMoves, Depth, false, MoveWithValue) :-
    Depth > 0,
    NewDepth is Depth - 1,
    findall(V-Move, (
        member(Move, ListOfMoves),
        move(GameState, Move, NewGameState),
        valid_moves(NewGameState, Moves),
        minimax(NewGameState, Moves, NewDepth, true, V-_)
    ), MovesWithValues),
    minlist_pairs(MovesWithValues, MoveWithValue).

select_view_or_move(GameState, ListOfMoves, Move) :-
    write('(V) to change the game view'), nl,
    write('or'), nl,
    write('Select the turtle you wish to move: '),
    peek_char(Char),
    char_to_lower(Char, LowerChar),
    if_then_else(
        (LowerChar = 'v'),
        change_view(GameState, ListOfMoves, Move),
        select_valid_move(GameState, ListOfMoves, Move)
    ).

change_view((Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame), ListOfMoves, Move) :-
    skip_line,
    write('1: Right'), nl,
    write('2: Left'), nl,
    write('3: Sliced column'), nl,
    write('4: All columns'), nl,
    write('5: Cancel'), nl,
    read_valid_number(1, 5, 'What view do you want?: ', Option),

    if_then_else(
        (Option = 5),
        (nl, !, select_view_or_move((Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame), ListOfMoves, Move)),
        (NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'left', Slice, OldGame))
    ),
    if_then_else(
        (Option = 3, CurrentPlayer = 1),
        (
            read_valid_number(1, Length, 'Choose the column to view: ', SelectedNumber),
            NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, SelectedNumber, OldGame)
        ),
        (NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'left', Slice, OldGame))
    ),
    if_then_else(
        (Option = 3, CurrentPlayer = 2),
        (
            read_valid_number(1, Length, 'Choose the column to view: ', SelectedNumber),
            NewSlice is (Length - SelectedNumber + 1),
            NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, NewSlice, OldGame)
        ),
        (NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'left', Slice, OldGame))
    ),
    if_then_else(
        (Option = 4),
        (NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, OldGame)),
        (NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'left', Slice, OldGame))
    ),
    if_then_else(
        (Option = 1),
        (NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'right', Slice, OldGame)),
        (NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'left', Slice, OldGame))
    ),
    
    display_game(NewGameState), !,
    game_cycle(NewGameState).

select_valid_move(GameState, ListOfMoves, Move) :-
    GameState = (_, _, Length, _, Turtles, _, _, _, _, _, _, _, _),
    repeat,
    read_valid_number(1, Turtles, '', SelectedNumber),
    int_to_char(SelectedNumber, CharNumber),
    
    or(member(((_, _, _, CharNumber, _)-(_, _, _, CharNumber, _),_), ListOfMoves), (write('No valid moves for this turtle.'), nl, fail)),
    
    include(match_block(CharNumber), ListOfMoves, BlockMoves),
    nl,
    display_moves(BlockMoves, Length, 1), !,
    length(BlockMoves, NumMoves),
    Max is (NumMoves + 1),
    read_valid_number(1, Max, 'Choose a move by entering the corresponding number: ', MoveNumber),
    if_then_else(
        (\+ (MoveNumber = Max)),
        nth1(MoveNumber, BlockMoves, Move),
        (nl, select_view_or_move(GameState, ListOfMoves, Move))
    ), !.


match_block(Block, ((_, _, _, Block, _)-(_, _, _, Block, _),_)).

% get_move_Str/2
% Gets the string for the player to read in atom form of the given move.
get_move_Str(((X1, _, D1, _, 1)-(X2, _, _, Block, 1), _), _, MoveStr) :- 
    X1 < 1,
    D1 < 1,
    atom_concat('Hatch turtle ', Block, TempStr1),
    atom_concat(TempStr1, ' to column ', TempStr2),
    int_to_char(X2, X2Str),
    atom_concat(TempStr2, X2Str, MoveStr).
get_move_Str(((X1, _, D1, _, 2)-(X2, _, _, Block, 2), _), Length, MoveStr) :- 
    X1 < 1,
    D1 < 1,
    atom_concat('Hatch turtle ', Block, TempStr1),
    atom_concat(TempStr1, ' to column ', TempStr2),
    NewX2 is (Length - X2 + 1),
    int_to_char(NewX2, X2Str),
    atom_concat(TempStr2, X2Str, MoveStr).
get_move_Str(((X1, _, _, _, 1)-(X2, _, _, _, 1), _), _, 'Move Left') :- X1 > X2.
get_move_Str(((X1, _, _, _, 1)-(X2, _, _, _, 1), _), _, 'Move Right') :- X1 < X2.
get_move_Str(((_, _, D1, _, 1)-(_, _, D2, _, 1), _), _, 'Move Backwards') :- D1 > D2.
get_move_Str(((_, _, D1, _, 1)-(_, _, D2, _, 1), _), _, 'Move Forward') :- D1 < D2.
get_move_Str(((X1, _, _, _, 2)-(X2, _, _, _, 2), _), _, 'Move Right') :- X1 > X2.
get_move_Str(((X1, _, _, _, 2)-(X2, _, _, _, 2), _), _, 'Move Left') :- X1 < X2.
get_move_Str(((_, _, D1, _, 2)-(_, _, D2, _, 2), _), _, 'Move Forward') :- D1 > D2.
get_move_Str(((_, _, D1, _, 2)-(_, _, D2, _, 2), _), _, 'Move Backwards') :- D1 < D2.

% display_moves/3
% Displays all valid moves with an index.
% Parameters:
% - Moves: List of moves.
% - Length: Length of the board.
% - Index: Starting index.
display_moves([], _, 1) :- write('No valid moves for this turtle.'), nl, !, fail.
display_moves([], _, Index) :- write(Index), write(': Cancel'), nl.
display_moves([Move | Rest], Length, Index) :-
    get_move_Str(Move, Length, MoveStr),
    write(Index), write(': '), write(MoveStr), nl,
    NextIndex is Index + 1,
    display_moves(Rest, Length, NextIndex).

level((_, 'H'-_, _, _, _, _, _, _, _, _, _, _, _), 0).
level((_, 'AI1'-_, _, _, _, _, _, _, _, _, _, _, _), 1).
level((_, 'AI2'-_, _, _, _, _, _, _, _, _, _, _, _), 2).
level((_, 'AI3'-_, _, _, _, _, _, _, _, _, _, _, _), 3).

% is_human receives a GameState and determines if the left element of GameType is 'H'
is_human((_, 'H'-_, _, _, _, _, _, _, _, _, _, _, _)).


% value/3
% Evaluates the current game state for a given player and calculates a numerical value
% indicating how favorable the state is for the player.
% Parameters:
% - GameState: The current state of the game.
% - Player: The player (1 or 2) for whom the evaluation is being made.
% - Value: The resulting evaluation score.
% value/3
% Evaluates the current game state for a given player and calculates a numerical value
% indicating how favorable the state is for the player.
% Parameters:
% - GameState: The current state of the game.
% - Player: The player (1 or 2) for whom the evaluation is being made.
% - Value: The resulting evaluation score.
value(GameState, 1, Value) :-
    % Extract relevant components for Player 1
    GameState = (Game, _, _, Depth, _, _, PlayerOneAvailable, _, PlayerOneScore, PlayerTwoScore, _, _, _),
    StartLine = 1,
    GoalLine = Depth,

    % Evaluate the value of the pieces on the board for Player 1
    evaluate_pieces(Game, 1, StartLine, GoalLine, PiecesValue),

    % Count unique X positions for diversity bonus
    findall(X, member((X, _, _, _, 1), Game), XPositions),
    sort(XPositions, UniqueXPositions),
    length(UniqueXPositions, DiversityBonus),

    % Evaluate the number of available pieces remaining for Player 1
    length(PlayerOneAvailable, AvailablePieces),

    % Calculate blocking penalties
    findall(1, (
        member((X, Y, Z, Piece, 1), Game),
        turtles_stack_weight(Game, X, Y, Z, StackWeight),
        char_to_int(Piece, PieceWeight),
        StackWeight >= PieceWeight
    ), BlockPenalties),
    length(BlockPenalties, BlockPenaltyCount),

    % Prioritize scoring points, advancing multiple pieces, and avoid blocking moves
    Value is PiecesValue + 120 * (PlayerOneScore - PlayerTwoScore) + AvailablePieces + DiversityBonus * 10 - BlockPenaltyCount * 20.

value(GameState, 2, Value) :-
    % Extract relevant components for Player 2
    GameState = (Game, _, _, Depth, _, _, _, PlayerTwoAvailable, PlayerOneScore, PlayerTwoScore, _, _, _),
    StartLine = Depth,
    GoalLine = 1,

    % Evaluate the value of the pieces on the board for Player 2
    evaluate_pieces(Game, 2, StartLine, GoalLine, PiecesValue),

    % Count unique X positions for diversity bonus
    findall(X, member((X, _, _, _, 2), Game), XPositions),
    sort(XPositions, UniqueXPositions),
    length(UniqueXPositions, DiversityBonus),

    % Evaluate the number of available pieces remaining for Player 2
    length(PlayerTwoAvailable, AvailablePieces),

    % Calculate blocking penalties
    findall(1, (
        member((X, Y, Z, Piece, 2), Game),
        turtles_stack_weight(Game, X, Y, Z, StackWeight),
        char_to_int(Piece, PieceWeight),
        StackWeight >= PieceWeight
    ), BlockPenalties),
    length(BlockPenalties, BlockPenaltyCount),

    % Prioritize scoring points, advancing multiple pieces, and avoid blocking moves
    Value is PiecesValue + 150 * (PlayerTwoScore - PlayerOneScore) + AvailablePieces + DiversityBonus * 10 - BlockPenaltyCount * 20.
% evaluate_pieces/5
% Computes the total evaluation value for all pieces based on their position and weight.
% Parameters:
% - Game: The list of pieces in the current game state.
% - Player: The player (1 or 2) for whom the evaluation is made.
% - StartLine: The starting line of the player.
% - GoalLine: The goal line for the player.
% - TotalValue: The total evaluation score for all pieces.
evaluate_pieces(Game, Player, StartLine, GoalLine, TotalValue) :-
    evaluate_pieces(Game, Player, StartLine, GoalLine, 0, TotalValue).

% Tail-recursive helper predicate to evaluate pieces.
% Parameters:
% - Game: Remaining pieces to evaluate.
% - Player: The player (1 or 2).
% - StartLine: The player's starting line.
% - GoalLine: The player's goal line.
% - Acc: Accumulator for the score.
% - TotalValue: Final accumulated score.
evaluate_pieces([], _, _, _, Acc, Acc).

% Evaluate player's pieces near the goal line (prioritize scoring).
evaluate_pieces([(_, _, GoalLine, Piece, CurrentPlayer)|Rest], CurrentPlayer, StartLine, GoalLine, Acc, TotalValue) :-
    % Convert piece value to integer weight
    char_to_int(Piece, PieceWeight),

    % Reward higher weights and scoring potential
    ScoreValue is PieceWeight * 20, % Prioritize scoring

    NewAcc is Acc + ScoreValue,
    evaluate_pieces(Rest, CurrentPlayer, StartLine, GoalLine, NewAcc, TotalValue).

% Evaluate player's pieces farther from the goal line (prioritize movement and options).
evaluate_pieces([(_, _, Z, Piece, CurrentPlayer)|Rest], CurrentPlayer, StartLine, GoalLine, Acc, TotalValue) :-
    Z \= GoalLine, % Not at goal line
    % Convert piece value to integer weight
    char_to_int(Piece, PieceWeight),

    % Reward higher weights and closeness to goal
    DistanceToGoal is abs(Z - GoalLine),
    PieceValue is PieceWeight * 10 + (30 - DistanceToGoal * DistanceToGoal), % Quadratic distance

    NewAcc is Acc + PieceValue,
    evaluate_pieces(Rest, CurrentPlayer, StartLine, GoalLine, NewAcc, TotalValue).

% Evaluate opponent's pieces near the start line (prioritize pushing back).
evaluate_pieces([(_, _, StartLine, Piece, Opponent)|Rest], CurrentPlayer, StartLine, GoalLine, Acc, TotalValue) :-
    Opponent \= CurrentPlayer,
    % Convert piece value to integer weight
    char_to_int(Piece, PieceWeight),

    % Penalize opponent progress and prioritize pushing back
    PushBackValue is -1 * (PieceWeight * 15),

    NewAcc is Acc + PushBackValue,
    evaluate_pieces(Rest, CurrentPlayer, StartLine, GoalLine, NewAcc, TotalValue).

% Evaluate opponent's pieces farther from the start line (discourage progress).
evaluate_pieces([(_, _, Z, Piece, Opponent)|Rest], CurrentPlayer, StartLine, GoalLine, Acc, TotalValue) :-
    Opponent \= CurrentPlayer,
    Z \= StartLine, % Not near start line
    % Convert piece value to integer weight
    char_to_int(Piece, PieceWeight),

    % Penalize opponent progress
    DistanceToStart is abs(Z - StartLine),
    BaseValue is -1 * (PieceWeight * 6 + DistanceToStart * DistanceToStart), % Quadratic penalty

    NewAcc is Acc + BaseValue,
    evaluate_pieces(Rest, CurrentPlayer, StartLine, GoalLine, NewAcc, TotalValue).

/* 
 * turtles_stack_weight(+Game, +StackX, +StackY, +StackZ, -Weight)
 * Calculates the sum of the weights of turtles above a specific turtle in the given stack.
 * 
 * Parameters:
 * - Game: The current state of the board, represented as a list of tuples (X, Y, Z, Piece, Player).
 * - StackX: The X coordinate of the stack being evaluated.
 * - StackY: The Y coordinate (height) of the base turtle in the stack.
 * - StackZ: The Z coordinate of the stack being evaluated.
 * - Weight: The total weight of turtles above the base turtle in the stack.
 */
turtles_stack_weight(Game, StackX, StackY, StackZ, Weight):- turtles_stack_weight(Game, StackX, StackY, StackZ, Weight, 0).
turtles_stack_weight([],_,_,_,Weight,Weight).

% Case 1: A turtle in the same stack (X = StackX and Z = StackZ) and above the base (Y > StackY).
turtles_stack_weight([(StackX, PieceY, StackZ, Piece, _) | PiecesT], StackX, StackY, StackZ, Weight, Acc) :-
    PieceY > StackY,
    char_to_int(Piece, PieceWeight),
    Acc1 is Acc + PieceWeight,
    turtles_stack_weight(PiecesT, StackX, StackY, StackZ, Weight, Acc1).

% Case 2: A turtle in the same stack but at or below the base (Y =< StackY).
turtles_stack_weight([(StackX, PieceY, StackZ, _, _) | PiecesT], StackX, StackY, StackZ, Weight, Acc) :-
    PieceY =< StackY,
    turtles_stack_weight(PiecesT, StackX, StackY, StackZ, Weight, Acc).

% Case 3: A turtle not in the same stack (either X \= StackX or Z \= StackZ).
turtles_stack_weight([(PieceX, _, PieceZ, _, _) | PiecesT], StackX, StackY, StackZ, Weight, Acc) :-
    not_same_stack(PieceX, PieceZ, StackX, StackZ),
    turtles_stack_weight(PiecesT, StackX, StackY, StackZ, Weight, Acc).

% Helper predicate to check if a turtle is not in the same stack.
not_same_stack(PieceX, _, StackX, _) :-
    PieceX \= StackX, !.
not_same_stack(_, PieceZ, _, StackZ) :-
    PieceZ \= StackZ.