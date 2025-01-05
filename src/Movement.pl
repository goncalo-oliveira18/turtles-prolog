/* Movement.pl */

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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((0, 0, 0, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 'direct'),
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 2, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((0, 0, 0, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 'direct'),
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 2, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-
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

    chained_move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
            ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
            (GameWithMovement, _, Length, Depth, Turtles, _, RecursiveNewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _), AbovePieces),

    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 1) | GameWithMovement],
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    select(Piece, RecursiveNewPlayerOneAvailablePieces, NewPlayerOneAvailablePieces).


% Case when there are no pieces to move in the target position (Move Left)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-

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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-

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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-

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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-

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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-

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
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], NewX, Z, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).


% Case when target position isn't empty and in the target position there are pieces to move (Move Right)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-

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
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], NewX, Z, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).


% Case when target position isn't empty and in the target position there are pieces to move (Move Backwards)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-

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
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).


% Case when target position isn't empty and in the target position there are pieces to move (Move Forward)
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((X, Y, Z, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), _), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-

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
    chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _), AbovePieces),

    update_stack_positions([(X, Y, Z, Piece, CurrentPlayer) | StackPiecesAbove], X, NewZ, NewHeight, Y, GameWithMovement, NewGame),
    % Ensure the new moves do NOT undo the last moves
    \+ undoes_last_moves(OldGame, NewGame),
    switch_player(CurrentPlayer, NextPlayer).

% Case when the turtle is leaving the board but not scoring (Moving Left)
% Can only be called in a chain reaction
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((1, Y, Z, Piece, CurrentPlayer)-(0, NewHeight, Z, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :- 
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((Length, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, Z, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :- 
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
      ((X, Y, Depth, Piece, 1)-(X, NewHeight, NewZ, Piece, 1), 'direct'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
      ((X, Y, Depth, Piece, CurrentPlayer)-(X, NewHeight, NewZ, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
      ((X, Y, 1, Piece, 2)-(X, NewHeight, 0, Piece, 2), 'direct'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 1, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
      ((X, Y, 1, Piece, CurrentPlayer)-(X, NewHeight, 0, Piece, CurrentPlayer), 'chained'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, NextPlayer, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((0, 0, 0, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 'direct'), 
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, Game)) :-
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
move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, OldGame), 
     ((0, 0, 0, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 'direct'),
     (NewGame, NextPlayerType-PlayerType, Length, Depth, Turtles, 1, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, Game)) :-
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
     chained_move((Game, PlayerType-NextPlayerType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
            ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
            (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, RecursiveNewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _), AbovePieces),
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
chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, _, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, _), 
     ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
     (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _),
     _) :-
    % Attempt recursive move
    move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
         ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
         (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore, View, 0, WaitAI, _)).

% Case 2: Move fails
% Handles the failure case where the move cannot be executed. Instead, removes the involved pieces and adds them to available pieces.
chained_move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, _, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, _), 
     ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
     (GameWithMovement, _, Length, Depth, Turtles, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, _),
     AbovePieces) :-
    % Recursive move fails; remove the next piece and above pieces and add them to available pieces
    \+ move((UpdatedGame, PlayerType-NextPlayerType, Length, Depth, Turtles, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _, WaitAI, []), 
             ((NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 'chained'), 
             (_, _, _, _, _, _, _, _, _, _, _, _, _, _)),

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
    GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _, _),
    % Use findall to collect all valid moves
    findall(
        ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer), 'direct'),
        move(GameState, ((X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer), 'direct'), _),
        ListOfMoves
    ).