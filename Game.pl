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

/* turtles_stack_weight(+Game,+X,+Z,-Weight)
* Returns the sum of the weights of a given position in the board
*/
turtles_stack_weight(Game, X, Z, Weight):- turtles_stack_weight(Game,X,Z,Weight,0).
turtles_stack_weight([],_,_,Weight,Weight).

turtles_stack_weight([(X,_,Z,Piece,_) | PiecesT], X, Z, Weight, Acc):-  char_to_int(Piece,PieceWeight),
                                                                        Acc1 is Acc + PieceWeight,
                                                                        turtles_stack_weight(PiecesT, X, Z, Weight, Acc1).

turtles_stack_weight([_ | PiecesT], X, Z, Weight, Acc):- turtles_stack_weight(PiecesT, X, Z, Weight, Acc).

/* 
 * turtles_position_top_weight(+Game, +X, +Z, +Piece, -Weight, -Height, -CurrentWeightAbove)
 * Calculates information about the stack of turtles at a given position (X, Z) on the board:
 * 
 * - If the position is empty, returns `Height = 0`, indicating that the piece can move there.
 * - If the position is occupied but no turtle in the stack has a weight greater than the moving turtle's weight, 
 *   returns `Height = -1`, indicating that the move is invalid.
 * - Otherwise, returns the smallest weight greater than the moving turtle's weight and its corresponding height.
 * - Additionally, calculates the total weight of turtles above the moving turtle at its original position.
 * 
 * Parameters:
 * - Game: Current state of the board as a list of tuples (X, Y, Z, Piece, Player).
 * - X, Z: Target position for the move.
 * - Piece: The turtle to move, represented as a tuple (PieceX, PieceY, PieceZ, PieceChar, CurrentPlayer).
 * - Weight: The smallest weight greater than the turtle's weight at the target position (or 1000 if no such turtle exists).
 * - Height: Height at the target position where the moving turtle can land (0 if empty, -1 if invalid).
 * - CurrentWeightAbove: Total weight of turtles above the moving turtle in its original stack.
 */
turtles_position_top_weight(Game, X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), Weight, Height, CurrentWeightAbove, CurrentPiecesAbove, PieceAbovePivot) :-
    turtles_position_top_weight(Game, X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), 1000, 0, 0, Weight, Height, CurrentWeightAbove).

% Base case: The end of the board list has been reached.
% - If no conditions have been met, return the current minimum weight and height.
% - CurrentWeightAboveAcc is returned as CurrentWeightAbove.
turtles_position_top_weight([], _, _, _, Weight, Height, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAboveAcc).

% Case 1: The current turtle in the stack has a weight smaller than the moving turtle's weight.
% - Update the accumulated weight of turtles above the moving turtle at its original position.
% - Continue processing the rest of the board.
turtles_position_top_weight([(PieceX, _, PieceZ, BoardPiece, _) | BoardPiecesT], X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), MinBiggerWeight, MinHeight, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove) :-
    char_to_int(BoardPiece, BoardPieceWeight),
    char_to_int(Piece, PieceWeight),
    BoardPieceWeight < PieceWeight,  % Current turtle has a smaller weight.
    !,
    NewCurrentWeightAboveAcc is CurrentWeightAboveAcc + BoardPieceWeight,  % Update weight above.
    turtles_position_top_weight(BoardPiecesT, X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), MinBiggerWeight, MinHeight, NewCurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove).

% Case 2: The current turtle in the stack has a weight greater than the moving turtle's weight.
% - Update the minimum weight and corresponding height if conditions are met.
turtles_position_top_weight([(X, BoardPieceY, Z, BoardPiece, _) | BoardPiecesT], X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), MinBiggerWeight, _, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove) :-
    char_to_int(BoardPiece, BoardPieceWeight),
    char_to_int(Piece, PieceWeight),
    BoardPieceWeight > PieceWeight,  % Current turtle has a greater weight.
    BoardPieceWeight < MinBiggerWeight,  % Update if it is smaller than the current minimum.
    !,
    turtles_position_top_weight(BoardPiecesT, X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), BoardPieceWeight, BoardPieceY, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove).

% Case 3: The position is occupied but no valid move is possible.
% - If the height is 0 and there is no valid move, return `Height = -1`.
turtles_position_top_weight([(X, _, Z, _, _) | BoardPiecesT], X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), MinBiggerWeight, MinHeight, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove) :-
    MinHeight == 0,  % Position is occupied and no valid height has been set.
    !,
    turtles_position_top_weight(BoardPiecesT, X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), MinBiggerWeight, -1, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove).

% Case 4: Skip the current turtle if it doesn't meet any conditions.
% - Continue processing the rest of the board without updating the state.
turtles_position_top_weight([_ | BoardPiecesT], X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), MinBiggerWeight, MinHeight, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove) :-
    turtles_position_top_weight(BoardPiecesT, X, Z, (PieceX, PieceY, PieceZ, Piece, CurrentPlayer), MinBiggerWeight, MinHeight, CurrentWeightAboveAcc, Weight, Height, CurrentWeightAbove).



/* valid_place_piece(+Game, +Length, +CurrentPlayer, +Piece, -ListOfMoves)
 * Determines all possible valid moves for a given piece that hasn't been placed on the board yet.
 * The piece can only be placed at positions where Y = 1 (the base layer of the board).
 * 
 * Parameters:
 *  - Game: The current state of the board represented as a list of tuples (X, Y, Z, Piece, Player).
 *  - Length: The current length of the board in one direction (X-coordinate).
 *  - CurrentPlayer: The player who owns the piece.
 *  - Piece: The piece to be placed, represented as a character (e.g., '1', '2').
 *  - ListOfMoves: The output list containing all valid moves for the piece.
 */
valid_place_piece(Game, Length, CurrentPlayer, Piece, ListOfMoves) :- 
    valid_place_piece(Game, Length, CurrentPlayer, Piece, ListOfMoves, []).  % Initialize accumulator.

% Base case: If there are no more positions (Length = 0), return the accumulated list of moves.
valid_place_piece(_, 0, _, _, ListOfMoves, ListOfMoves).

% Recursive case: Check if the piece can be placed at the current position (Length, 1).
valid_place_piece(Game, Length, CurrentPlayer, Piece, ListOfMoves, ListOfMovesAcc) :-
    turtles_position_top_weight(Game, Length, 1, (0,0,0,Piece,CurrentPlayer), _, Height, _),  % Check the stack at (Length, 1). turtles_position_top_weight needs to be passed a Piece/5 to also check the weight above the turtle. As this turtle isn't in the board yet, we can pass its coordinates as (0,0,0), as the weight above it will always be zero
    Length1 is Length - 1,
    Height >= 0,  % Ensure the position is valid (Height >= 0 indicates it's a valid placement).
    !,
    Height1 is Height + 1,  % Determine the new Y-coordinate for the piece on the stack.
    NewMove = (Length, Height1, 1, Piece, CurrentPlayer),  % Construct the new move.
    valid_place_piece(Game, Length1, CurrentPlayer, Piece, ListOfMoves, [NewMove | ListOfMovesAcc]).  % Continue checking the next position (Length - 1).

% Recursive case: Continue checking the next position (Length - 1) if no move was made.
valid_place_piece(Game, Length, CurrentPlayer, Piece, ListOfMoves, ListOfMovesAcc) :-
    Length1 is Length - 1,
    valid_place_piece(Game, Length1, CurrentPlayer, Piece, ListOfMoves, ListOfMovesAcc).  % Continue checking the next position (Length - 1).

/* valid_place_pieces(+Game, +Length, +CurrentPlayer, +Pieces, -ListOfAllMoves)
 * Determines all valid moves for a list of pieces.
 * 
 * Parameters:
 *  - Game: The current state of the board represented as a list of tuples (X, Y, Z, Piece, Player).
 *  - Length: The current length of the board in one direction (X-coordinate).
 *  - CurrentPlayer: The player who owns the pieces.
 *  - Pieces: A list of pieces to be placed, each represented as a character (e.g., ['1', '2']).
 *  - ListOfAllMoves: The output list containing all valid moves for the pieces.
 */
valid_place_pieces(Game, Length, CurrentPlayer, Pieces, ListOfMoves):- valid_place_pieces(Game, Length, CurrentPlayer, Pieces, ListOfMoves, []).

valid_place_pieces(_, _, _, [], ListOfMoves, ListOfMoves).  % Base case: If there are no more pieces, return an empty list of moves.

valid_place_pieces(Game, Length, CurrentPlayer, [Piece | PiecesT], ListOfMoves, ListOfMovesAcc) :-
    valid_place_piece(Game, Length, CurrentPlayer, Piece, PieceListOfMoves),  % Compute valid moves for the current piece.
    append(ListOfMovesAcc, PieceListOfMoves, NewListOfMovesAcc),
    valid_place_pieces(Game, Length, CurrentPlayer, PiecesT, ListOfMoves, NewListOfMovesAcc).  % Recur for the remaining pieces.



/* valid_move_piece(+Game, +Length, +Depth, +CurrentPlayer, +Piece, -ListOfMoves)
 * Finds all valid moves for a piece already on the board.
 * The piece can move forward, backward, left, or right.
 *
 * Parameters:
 *  - Game: Current state of the board.
 *  - Length: Width of the board (X-axis limit).
 *  - Depth: Depth of the board (Z-axis limit).
 *  - CurrentPlayer: The player who owns the piece.
 *  - Piece: The piece to move, represented as a tuple (X, Y, Z, PieceChar, CurrentPlayer).
 *  - ListOfMoves: The resulting list of valid moves for the piece.
 */
valid_move_piece(Game, Length, Depth, CurrentPlayer, (X, Y, Z, Piece, CurrentPlayer), ListOfMoves) :-
    findall(
        Move,
        (
            % Generate candidate moves and validate them.
            valid_candidate_move(Game, Length, Depth, (X, Y, Z, Piece, CurrentPlayer), Move)
        ),
        ListOfMoves  % Collect all valid moves.
    ).

/* valid_candidate_move(+Game, +Length, +Depth, +X, +Z, +PieceWeight, +Piece, +CurrentPlayer, -Move)
 * Helper predicate to generate and validate individual moves.
 
move(Game, Length, Depth, (X, Y, Z, Piece, CurrentPlayer)-(NewX, NewHeight, NewZ, Piece, CurrentPlayer)) :-
    % Generate candidate positions: move left, right, backward, or forward.
    (
        (NewX is X - 1, NewX > 0, NewZ = Z);  % Move left.
        (NewX is X + 1, NewX =< Length, NewZ = Z);  % Move right.
        (NewZ is Z - 1, NewZ > 0, NewX = X);  % Move backward.
        (NewZ is Z + 1, NewZ =< Depth, NewX = X)  % Move forward.
    ),
    % Validate the new position using `turtles_position_top_weight`.
    turtles_position_top_weight(Game, NewX, NewZ, (X, Y, Z, Piece, CurrentPlayer), _, Height, CurrentWeightAbove),
    char_to_int(Piece, PieceWeight),
    Height >= 0,  % Ensure the new position is valid.
    CurrentWeightAbove < PieceWeight,
    NewHeight is Height + 1.  % Determine the new height.
*/

% Main predicate to retrieve all valid moves for all pieces of the current player that are already in play.
% - Game: Current state of the board, represented as a list of tuples (X, Y, Z, Piece, Player).
% - Length: Width of the board (X-axis limit).
% - Depth: Depth of the board (Z-axis limit).
% - CurrentPlayer: The player whose pieces are being checked for valid moves.
% - ListOfMoves: The final output list containing all valid moves for the current player's pieces.
valid_move_pieces(Game, Game, Length, Depth, CurrentPlayer, ListOfMoves) :-
    % Initialize the accumulator as an empty list.
    valid_move_pieces(Game, Game, Length, Depth, CurrentPlayer, ListOfMoves, []).

% Base case: If there are no more pieces to process (empty list of pieces), return the accumulated list of moves.
% - ListOfMovesAcc: The accumulated list of valid moves so far.
% - ListOfMoves: The final output list (same as ListOfMovesAcc when there are no more pieces).
valid_move_pieces(_, [], _, _, _, ListOfMoves, ListOfMoves).

% Recursive case 1: Process a piece owned by the CurrentPlayer.
% - (X, Y, Z, Piece, CurrentPlayer): Represents a piece on the board belonging to CurrentPlayer.
% - PiecesT: The tail of the list of pieces (remaining pieces to process).
% - PieceListOfMoves: List of valid moves for the current piece.
% - NewListOfMovesAcc: Updated accumulator with the valid moves for the current piece added.
valid_move_pieces(Game, [(X, Y, Z, Piece, CurrentPlayer) | PiecesT], Length, Depth, CurrentPlayer, ListOfMoves, ListOfMovesAcc) :-
    % Retrieve the valid moves for the current piece.
    valid_move_piece(Game, Length, Depth, CurrentPlayer, (X, Y, Z, Piece, CurrentPlayer), PieceListOfMoves),
    % Append the valid moves for this piece to the accumulator.
    append(ListOfMovesAcc, PieceListOfMoves, NewListOfMovesAcc),
    % Recur with the rest of the pieces.
    valid_move_pieces(Game, PiecesT, Length, Depth, CurrentPlayer, ListOfMoves, NewListOfMovesAcc).

% Recursive case 2: Skip a piece that does not belong to the CurrentPlayer.
% - [_ | PiecesT]: Skip the current piece and process the remaining pieces.
% - ListOfMovesAcc remains unchanged.
valid_move_pieces(Game, [_ | PiecesT], Length, Depth, CurrentPlayer, ListOfMoves, ListOfMovesAcc) :-
    % Recur with the rest of the pieces, ignoring the current one.
    valid_move_pieces(Game, PiecesT, Length, Depth, CurrentPlayer, ListOfMoves, ListOfMovesAcc).

/*
%valid_moves(+GameState, -ListOfMoves).
valid_moves((Game, Length, _, 1, PlayerOneAvailablePieces, _, _, _), ListOfMoves):-
        valid_place_pieces(Game, Length, 1, PlayerOneAvailablePieces, ListOfMoves).

valid_moves((Game, Length, _, 2, _, PlayerTwoAvailablePieces, _, _), ListOfMoves):-
        valid_place_pieces(Game, Length, 2, PlayerTwoAvailablePieces, ListOfMoves).

*/
/*move_piece(+Game,+CurrentPlayer, +Move, -NewGame)
* Moves a piece that is already placed in the board
*/
move_piece(Game, CurrentPlayer, (NewX,NewY,NewZ,Piece), NewGame):- append(Aux1, [(_,_,_,Piece,CurrentPlayer) | Aux2], Game),
                                                                   append(Aux1, Aux2, GameWithoutPiece),
                                                                   append(GameWithoutPiece, [(NewX,NewY,NewZ,Piece,CurrentPlayer)], NewGame).

place_piece(Game, CurrentPlayer, PlayerAvailablePieces, (NewX,NewY,NewZ,Piece), NewGame, NewPlayerAvailablePieces):- append(Aux1, [Piece | Aux2], PlayerAvailablePieces),
                                                                                                      append(Aux1, Aux2, NewPlayerAvailablePieces),
                                                                                                      append(Game, [(NewX,NewY,NewZ,Piece,CurrentPlayer)], NewGame).

%move(+GameState, +Move, -NewGameState).
%Player 1 making the move
%Piece is already in the board
/*
move((Game, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), Move,NewGameState):-
        %valid
        move_piece(Game,1,Move, NewGame),
        NewGameState = (NewGame,Length,Depth,2,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore).


%Player 1 making the move
%Piece isn't in the board yet
move((Game, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), Move,NewGameState):-
        %valid
        place_piece(Game,1,PlayerOneAvailablePieces, Move, NewGame, NewPlayerAvailablePieces),
        NewGameState = (NewGame,Length,Depth,2,NewPlayerAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore).

%Player 2 making the move
%Piece is already in the board
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), Move,NewGameState):-
        %valid
        move_piece(Game,2,Move, NewGame),
        NewGameState = (NewGame,Length,Depth,1,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore).

%Player 2 making the move
%Piece isn't in the board yet
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), Move,NewGameState):-
        %valid
        place_piece(Game,2,PlayerTwoAvailablePieces, Move, NewGame, NewPlayerAvailablePieces),
        NewGameState = (NewGame,Length,Depth,1,PlayerOneAvailablePieces,NewPlayerAvailablePieces,PlayerOneScore,PlayerTwoScore).

*/
play :- GameConfig = ('H/H',2,4),
        initial_state(GameConfig, GameState),
       % move(GameState, (2,1,4,'3'),NewGameState),
        display_game(GameState).
    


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
     (NewGame, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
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
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 1), TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),
    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 1) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer), TargetStackWeightAbove),
    TargetStackWeightAbove < PieceWeight,
    NewNextPieceX is (NewX - X) + NewX,
    NewNextPieceZ is (NewZ - Z) + NewZ,

    move((UpdatedGame, Length, Depth, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
         (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, NewNextPieceY, NewNextPieceZ, NextPiece, NextPiecePlayer), 
         (GameWithMovement, Length, Depth, _, _, _, _,_)),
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

% Case when target position isn't empty for Player 2
move((Game, Length, Depth, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
     (X, Y, Z, Piece, 2)-(NewX, NewHeight, NewZ, Piece, 2), 
     (NewGame, Length, Depth, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)) :-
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
    evaluate_valid_move(Game, NewX, NewZ, (X, Y, Z, Piece, 2), TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, 1),
    StackWeightAbove < PieceWeight,
    NewHeight is LandingHeight + 1,

    % Remove all stacked pieces from the game
    remove_pieces([(X, Y, Z, Piece, 2) | StackPiecesAbove], Game, UpdatedGame),

    find_immediate_above(TargetStackPieces, LandingHeight, (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer), TargetStackWeightAbove),
    TargetStackWeightAbove < PieceWeight,
    NewNextPieceX is (NewX - X) + NewX,
    NewNextPieceZ is (NewZ - Z) + NewZ,

    move((UpdatedGame, Length, Depth, NextPiecePlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), 
         (NextPieceX, NextPieceY, NextPieceZ, NextPiece, NextPiecePlayer)-(NewNextPieceX, NewNextPieceY, NewNextPieceZ, NextPiece, NextPiecePlayer), 
         (GameWithMovement, Length, Depth, _, _, _, _,_)),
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