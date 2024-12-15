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
                                             GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0). 
%game_over(+GameState, -Winner).
game_over((_,_, _, _, _, _, PlayerOneScore, _), 1):- PlayerOneScore > 2.
game_over((_,_, _, _, _, _, _, PlayerTwoScore), 2):- PlayerTwoScore > 2.    

%display_game(+GameState)
display_game((Game,Length,Depth,_,_,_,_,_)):- getGameImg(Game, Length, _, Depth, GameImg),
                                              drawImage(GameImg).

%valid_moves(+GameState, -ListOfMoves).

/* turtles_stack_weight(+Game,+X,+Z,-Weight)
* Returns the sum of the weights of a given position in the board
*/
turtles_stack_weight(Game, X, Z, Weight):- turtles_stack_weight(Game,X,Z,Weight,0).
turtles_stack_weight([],_,_,Weight,Weight).

turtles_stack_weight([(X,_,Z,Piece,_) | PiecesT], X, Z, Weight, Acc):-  char_to_int(Piece,PieceWeight),
                                                                        Acc1 is Acc + PieceWeight,
                                                                        turtles_stack_weight(PiecesT, X, Z, Weight, Acc1).

turtles_stack_weight([_ | PiecesT], X, Z, Weight, Acc):- turtles_stack_weight(PiecesT, X, Z, Weight, Acc).


/* turtles_position_top_weight(+Game, +X, +Z, +PieceWeight, -Weight, -Height)
 * Returns the weight and height of the turtle with the smallest weight that is greater than the PieceWeight,
 * in a given stack from a position in the board. If the position is empty, the function returns height 0.
 * If the position is already occupied and there are no turtles with weight greater than PieceWeight,
 * it returns height -1 (indicating the turtle can't move to that position).
 */
turtles_position_top_weight(Game, X, Z, PieceWeight, Weight, Height) :-
    turtles_position_top_weight(Game, X, Z, PieceWeight, 1000, 0, Weight, Height).

% Base case: When the list is empty, return the smallest weight and its corresponding height.
% The stack is empty at this position, so it returns the current min weight and height (0 if empty).
turtles_position_top_weight([], _, _, _, Weight, Height, Weight, Height).

% Recursive case: Update weight and height if conditions are met.
% If there is a turtle with weight greater than PieceWeight and smaller than the current minimum weight,
% update Weight and Height accordingly.
turtles_position_top_weight([(X, BoardPieceY, Z, BoardPiece, _) | BoardPiecesT], X, Z, PieceWeight, MinBiggerWeight, MinHeight, Weight, Height) :-
    char_to_int(BoardPiece, BoardPieceWeight),
    BoardPieceWeight > PieceWeight,                 % Turtle weight is greater than PieceWeight
    BoardPieceWeight < MinBiggerWeight,            % Turtle weight is smaller than current minimum weight
    turtles_position_top_weight(BoardPiecesT, X, Z, PieceWeight, BoardPieceWeight, BoardPieceY, Weight, Height).

% Recursive case: If there is already a turtle in the position and no turtle with weight greater than PieceWeight,
% return height -1 as the position is occupied and the move can't be made.
turtles_position_top_weight([(X, _, Z, _, _) | BoardPiecesT], X, Z, PieceWeight, MinBiggerWeight, MinHeight, Weight, Height) :-
    MinHeight == 0,  % If the position is occupied, check if the height is 0 (empty)
    turtles_position_top_weight(BoardPiecesT, X, Z, PieceWeight, MinBiggerWeight, -1, Weight, Height).

% Recursive case: Skip the current piece and continue the search if no conditions are met.
% If the turtle does not meet the conditions, move to the next element in the list.
turtles_position_top_weight([_ | BoardPiecesT], X, Z, PieceWeight, MinBiggerWeight, MinHeight, Weight, Height) :-
    turtles_position_top_weight(BoardPiecesT, X, Z, PieceWeight, MinBiggerWeight, MinHeight, Weight, Height).

                                                            

valid_place_pieces(_,_,_,[],[]).
valid_place_pieces(Game, Length, CurrentPlayer, [PiecesH | PiecesT], ListOfMoves).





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


play :- GameConfig = ('H/H',2,4),
        initial_state(GameConfig, GameState),
       % move(GameState, (2,1,4,'3'),NewGameState),
        display_game(GameState).
    
