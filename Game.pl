:- ensure_loaded('./utils.pl').
:- ensure_loaded('./view.pl').

%play :- getGameImg([], 2, _, 4, Img), drawImage(Img).

example :- getGameImg([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], 2, _, 4, Img), drawImage(Img).

initial_pieces(Pieces):- Pieces = ['1','2','3','4','5'].

%GameConfig = (GameType, Length, Depth)
%GameState = (Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)
initial_state((_,Length,Depth), GameState):- CurrentPlayer = 2,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).
                                             GameState = ([(1,2,4,'4',1),(1,4,4,'2',2),(2,1,2,'7',1),(1,1,1,'2',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).  
%game_over(+GameState, -Winner).
game_over((_,_, _, _, _, _, PlayerOneScore, _), 1):- PlayerOneScore > 2.
game_over((_,_, _, _, _, _, _, PlayerTwoScore), 2):- PlayerTwoScore > 2.    

%display_game(+GameState)
display_game((Game,Length,Depth,_,_,_,_,_)):- getGameImg(Game, Length, _, Depth, GameImg),
                                              drawImage(GameImg).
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
evaluate_valid_move([BoardPiece | BoardPiecesT], TargetX, TargetZ, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), CurrentTargetWeight, CurrentLandingHeight, StackWeightAboveAcc, StackPiecesAboveAcc, TargetStackPiecesAcc, _ ,TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle):-
    BoardPiece == (PieceX, PieceY, PieceZ, Piece, CurrentPlayer),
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
update_stack_positions([(_, OldHeight, _, Piece, Player) | Rest], 
                       NewX, NewZ, NewHeight, BaseHeight, Game, FinalGame) :-
    % Calculate the new height for the piece based on its original height and the base height.
    AdjustedHeight is NewHeight + OldHeight - BaseHeight,
    % Add the piece to the new position with its adjusted height.
    append(Game, [(NewX, AdjustedHeight, NewZ, Piece, Player)], UpdatedGame),
    % Recursively process the remaining pieces in the stack.
    update_stack_positions(Rest, NewX, NewZ, NewHeight, BaseHeight, UpdatedGame, FinalGame).


% Auxiliary function to find the piece immediately above a given height
% Parameters:
% - Stack: List of pieces at the target position.
% - Height: The height to compare against.
% - AbovePiece: The piece immediately above the given height, if found.
find_immediate_above(Stack, Height, AbovePiece, SumWeight):- find_immediate_above(Stack, Height, AbovePiece, 0, SumWeight).
find_immediate_above([], _, _, SumWeight, SumWeight).

find_immediate_above([(X, Y, Z, P, Player) | Rest], Height, (X, Y, Z, P, Player), SumWeightAcc, SumWeight) :-
    Y =:= Height + 1, !,  % Match the height immediately above.
    char_to_int(P, PWeight),
    NewSumWeightAcc is SumWeightAcc + PWeight,
    find_immediate_above(Rest, Height, (X, Y, Z, P, Player), NewSumWeightAcc, SumWeight).

find_immediate_above([(_, Y, _, P, _) | Rest], Height, AbovePiece, SumWeightAcc, SumWeight) :-
    Y > Height, !,
    char_to_int(P, PWeight),
    NewSumWeightAcc is SumWeightAcc + PWeight,
    find_immediate_above(Rest, Height, AbovePiece, NewSumWeightAcc, SumWeight).

find_immediate_above([_ | Rest], Height, AbovePiece, SumWeightAcc, SumWeight) :-
    find_immediate_above(Rest, Height, AbovePiece, SumWeightAcc, SumWeight).  % Continue searching.

% extract_pieces/2
% Extracts the fourth element (Piece) from each tuple in the input list of pieces.
%
% Parameters:
% - []: Base case for an empty list, resulting in an empty output list.
% - [(_, _, _, Piece, _) | Rest]: Decomposes the first tuple in the input list and extracts the fourth element (Piece).
% - Pieces: Output list containing only the extracted pieces.
%
% Recursively processes the rest of the input list to extract all pieces.
extract_pieces([], []). % Base case: no more elements to process.
extract_pieces([(_, _, _, Piece, _) | Rest], [Piece | Pieces]) :-
    extract_pieces(Rest, Pieces). % Recursive step: process the rest of the list.


% append_pieces/3
% Appends the extracted pieces from a list of tuples to another list of available pieces.
%
% Parameters:
% - StackPiecesAbove: List of tuples representing stacked pieces above the current turtle.
% - PlayerAvailablePieces: List of pieces currently available to the player.
% - NewPlayerAvailablePieces: Resulting list of available pieces after appending the extracted pieces.
%
% Steps:
% 1. Extracts the fourth element (Piece) from each tuple in StackPiecesAbove using extract_pieces/2.
% 2. Appends the extracted pieces to the PlayerAvailablePieces list to form NewPlayerAvailablePieces.
append_pieces(StackPiecesAbove, PlayerAvailablePieces, NewPlayerAvailablePieces) :-
    extract_pieces(StackPiecesAbove, ExtractedPieces), % Extract pieces from the stack.
    append(PlayerAvailablePieces, ExtractedPieces, NewPlayerAvailablePieces). % Append them to the player's available pieces.


% Wrapper: Counts scores for each player based on leaving pieces.
% This predicate simplifies the call by initializing accumulators for Player 1 and Player 2 scores.
% Parameters:
% - LeavingPieces: List of pieces leaving the board, each represented as (X, Y, Z, Piece, Player).
% - PlayerOneScore: The final score for Player 1 after counting all pieces.
% - PlayerTwoScore: The final score for Player 2 after counting all pieces.
count_scores(LeavingPieces, PlayerOneScore, PlayerTwoScore) :-
    count_scores(LeavingPieces, 0, PlayerOneScore, 0, PlayerTwoScore).

% Internal: Uses accumulators to count scores recursively.
% Base case: When no pieces are left, return the accumulated scores.
count_scores([], P1, P1, P2, P2).

% Recursive case: Handles pieces belonging to Player 1.
% If the current piece belongs to Player 1, increment the Player 1 accumulator and continue recursion.
count_scores([(_, _, _, _, 1) | Rest], P1Acc, P1, P2Acc, P2) :-
    P1Next is P1Acc + 1,
    count_scores(Rest, P1Next, P1, P2Acc, P2).

% Recursive case: Handles pieces belonging to Player 2.
% If the current piece belongs to Player 2, increment the Player 2 accumulator and continue recursion.
% Parameters:
count_scores([(_, _, _, _, 2) | Rest], P1Acc, P1, P2Acc, P2) :-
    P2Next is P2Acc + 1,
    count_scores(Rest, P1Acc, P1, P2Next, P2).

% Case when the piece is not yet on the board for Player 1 and the desired position is empty
move((Game, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (0, 0, 0, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 
     (NewGame, Length, Depth, 2, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
    % Ensure the piece is available for Player 1 and not already placed on the board
    member(Piece, PlayerOneAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is 1,
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 1), 1000, 0, 0, [], [],0),
    NewHeight is 1,
    % Add the turtle to the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 1) | Game],
    select(Piece, PlayerOneAvailablePieces, NewPlayerOneAvailablePieces).

% Case when the piece is not yet on the board for Player 1 but the desired position isn't empty
move((Game, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (0, 0, 0, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 
     (NewGame, Length, Depth, 2, NewPlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
    % Ensure the piece is available for Player 1 and not already placed on the board
    member(Piece, PlayerOneAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is 1,

    char_to_int(Piece, PieceWeight),

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 1), _, LandingHeight, StackWeightAbove, _, TargetStackPieces, 0),
    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,

    find_immediate_above(TargetStackPieces, LandingHeight, (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer), TargetStackWeightAbove),
    TargetStackWeightAbove < PieceWeight,
    NewNextPieceX is NewX,
    NewNextPieceZ is NewZ + 1,

    move((Game, Length, Depth, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
         (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 
         (GameWithMovement, Length, Depth, _, _, _, _,_)),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 1) | GameWithMovement],
    select(Piece, PlayerOneAvailablePieces, NewPlayerOneAvailablePieces).


% Case when target position is empty for Player 1
move((Game, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (X, Y, Z, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 
     (NewGame, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, Z, Piece, 1), Game),
    % Ensure the move is within the board boundaries
    X > 0, Y > 0, X =< Length, Y =< Depth,
    % Generate possible movement options
    (
        (NewX is X - 1, NewX > 0, NewZ = Z);         % Move left
        (NewX is X + 1, NewX =< Length, NewZ = Z);  % Move right
        (NewZ is Z - 1, NewZ > 0, NewX = X);        % Move backward
        (NewZ is Z + 1, NewZ =< Depth, NewX = X)    % Move forward
    ),
    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 1), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 1) | StackPiecesAbove], Game, UpdatedGame),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    update_stack_positions(StackPiecesAbove, NewX, NewZ, NewHeight, Y, [(NewX, NewHeight, NewZ, Piece, 1) | UpdatedGame], NewGame).

% Case when target position isn't empty for Player 1
move((Game, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (X, Y, Z, Piece, 1)-(NewX, NewHeight, NewZ, Piece, 1), 
     (NewGame, Length, Depth, 2, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore)) :-
    member((X, Y, Z, Piece, 1), Game),
    % Ensure the move is within the board boundaries
    X > 0, Y > 0, X =< Length, Y =< Depth,
    (
        (NewX is X - 1, NewX > 0, NewZ = Z);         % Move left
        (NewX is X + 1, NewX =< Length, NewZ = Z);  % Move right
        (NewZ is Z - 1, NewZ > 0, NewX = X);        % Move backward
        (NewZ is Z + 1, NewZ =< Depth, NewX = X)    % Move forward
    ),

    char_to_int(Piece, PieceWeight),

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 1), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),
    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 1) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer), TargetStackWeightAbove),
    TargetStackWeightAbove < PieceWeight,
    NewNextPieceX is (NewX - X) + NewX,
    NewNextPieceZ is (NewZ - Z) + NewZ,

    move((UpdatedGame, Length, Depth, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
         (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 
         (GameWithMovement, Length, Depth, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore)),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    update_stack_positions(StackPiecesAbove, NewX, NewZ, NewHeight, Y, [(NewX, NewHeight, NewZ, Piece, 1) | GameWithMovement], NewGame).

% Case when the piece is not yet on the board for Player 1 and the desired position is empty
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (0, 0, 0, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 
     (NewGame, Length, Depth, 2, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
    % Ensure the piece is available for Player 2 and not already placed on the board
    member(Piece, PlayerTwoAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is 1,
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 2), 1000, 0, 0, [], [],0),
    NewHeight is 1,
    % Add the turtle to the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 2) | Game],
    select(Piece, PlayerTwoAvailablePieces, NewPlayerTwoAvailablePieces).

% Case when the piece is not yet on the board for Player 2 but the desired position isn't empty
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (0, 0, 0, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 
     (NewGame, Length, Depth, 2, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
    % Ensure the piece is available for Player 2 and not already placed on the board
    member(Piece, PlayerTwoAvailablePieces),
    % Generate valid X positions
    between(1, Length, NewX), % Generates values for NewX dynamically
    NewZ is 1,

    char_to_int(Piece, PieceWeight),

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (0, 0, 0, Piece, 2), _, LandingHeight, StackWeightAbove, _, TargetStackPieces, 0),
    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,

    find_immediate_above(TargetStackPieces, LandingHeight, (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer), TargetStackWeightAbove),
    TargetStackWeightAbove < PieceWeight,
    NewNextPieceX is NewX,
    NewNextPieceZ is NewZ + 1,

    move((Game, Length, Depth, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
         (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 
         (GameWithMovement, Length, Depth, _, _, _, _,_)),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    NewGame = [(NewX, NewHeight, NewZ, Piece, 1) | GameWithMovement],
    select(Piece, PlayerTwoAvailablePieces, NewPlayerTwoAvailablePieces).


% Case when target position is empty for Player 2
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
      (X, Y, Z, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 
     (NewGame, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, Z, Piece, 2), Game),
    % Ensure the move is within the board boundaries
    X > 0, Y > 0, X =< Length, Y =< Depth,
    % Generate possible movement options
    (
        (NewX is X - 1, NewX > 0, NewZ = Z);         % Move left
        (NewX is X + 1, NewX =< Length, NewZ = Z);  % Move right
        (NewZ is Z - 1, NewZ > 0, NewX = X);        % Move backward
        (NewZ is Z + 1, NewZ =< Depth, NewX = X)    % Move forward
    ),
    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 2), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 2) | StackPiecesAbove], Game, UpdatedGame),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    update_stack_positions(StackPiecesAbove, NewX, NewZ, NewHeight, Y, [(NewX, NewHeight, NewZ, Piece, 2) | UpdatedGame], NewGame).

% Case when turtle is leaving the board but not scoring 
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
      (X, Y, Z, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 
     (NewGame, Length, Depth, 1, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, Z, Piece, 2), Game),
    % Ensure the move is within the board boundaries
    X > 0, Y > 0, X =< Length, Y =< Depth,
    % Generate possible movement options
    (
        (NewX is X - 1, NewX == 0, NewZ = Z);         % Move left
        (NewX is X + 1, NewX == Length, NewZ = Z);  % Move right
        (NewZ is Z - 1, NewZ == 0, NewX = X)
    ),
    char_to_int(Piece, PieceWeight),
    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 2), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,
    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 2) | StackPiecesAbove], Game, UpdatedGame),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    append_pieces(StackPiecesAbove, [Piece | PlayerTwoAvailablePieces], NewPlayerTwoAvailablePieces).


% Case when turtle is leaving the board and involves scoring
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
      (X, Y, Z, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 
     (NewGame, Length, Depth, 1, PlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore)) :-
    % Find the current position of the turtle in the Game state
    member((X, Y, Z, Piece, 2), Game),

    % Ensure the move is within the board boundaries
    X > 0, Y > 0, X =< Length, Y =< Depth,
    NewZ is Z + 1, NewZ =:= Depth + 1, NewX = X,

    % Evaluate the move validity
    char_to_int(Piece, PieceWeight),
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 2), 1000, 0, StackWeightAbove, StackPiecesAbove, [], 1),
    StackWeightAbove < PieceWeight,
    NewHeight is 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 2) | StackPiecesAbove], Game, UpdatedGame),

    % Combine leaving pieces
    LeavingPieces = [(X, Y, Z, Piece, 2) | StackPiecesAbove],

    % Count scores for each player
    count_scores(LeavingPieces, PlayerOneIncrement, PlayerTwoIncrement),

    % Update scores
    NewPlayerOneScore is PlayerOneScore + PlayerOneIncrement,
    NewPlayerTwoScore is PlayerTwoScore + PlayerTwoIncrement,

    % Update PlayerTwoAvailablePieces
    append_pieces(StackPiecesAbove, PlayerTwoAvailablePieces, NewPlayerTwoAvailablePieces),

    % Final updated game state
    NewGame = UpdatedGame.

% Case when target position isn't empty for Player 2
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (X, Y, Z, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 
     (NewGame, Length, Depth, 1, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore, NewPlayerTwoScore)) :-
    member((X, Y, Z, Piece, 2), Game),
    % Ensure the move is within the board boundaries
    X > 0, Y > 0, X =< Length, Y =< Depth,
    (
        (NewX is X - 1, NewX > 0, NewZ = Z);         % Move left
        (NewX is X + 1, NewX =< Length, NewZ = Z);  % Move right
        (NewZ is Z - 1, NewZ > 0, NewX = X);        % Move backward
        (NewZ is Z + 1, NewZ =< Depth, NewX = X)    % Move forward
    ),

    char_to_int(Piece, PieceWeight),

    % Evaluate whether the move to the target position is valid
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 2), _, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),
    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 2) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer), TargetStackWeightAbove),
    TargetStackWeightAbove < PieceWeight,
    NewNextPieceX is (NewX - X) + NewX,
    NewNextPieceZ is (NewZ - Z) + NewZ,

    move((UpdatedGame, Length, Depth, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
         (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, _, NewNextPieceZ, NextPiece, NextPiecePlayer), 
         (GameWithMovement, Length, Depth, _, NewPlayerOneAvailablePieces, NewPlayerTwoAvailablePieces, NewPlayerOneScore,NewPlayerTwoScore)),
    % Add the turtle to the new position, adjust heights and add stacked pieces at the new position
    update_stack_positions(StackPiecesAbove, NewX, NewZ, NewHeight, Y, [(NewX, NewHeight, NewZ, Piece, 2) | GameWithMovement], NewGame).


% valid_moves/2
% Finds all valid moves for the current player and saves them in a list.
% Parameters:
% - GameState: Current game state as a tuple.
% - ListOfMoves: List of all possible moves.
valid_moves(GameState, ListOfMoves) :-
    GameState = (_, _, _, CurrentPlayer, _, _, _, _),
    % Use findall to collect all valid moves
    findall(
        (X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer),
        move(GameState, (X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer), _),
        ListOfMoves
    ).