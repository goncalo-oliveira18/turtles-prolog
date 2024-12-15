:- ensure_loaded('./view.pl').

%play :- getGameImg([], 2, _, 4, Img), drawImage(Img).

example :- getGameImg([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], 2, _, 4, Img), drawImage(Img).

initial_pieces(Pieces):- Pieces = ['1','2','3','4','5'].

%GameConfig = (GameType, Length, Depth)
%GameState = (Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)
initial_state((_,Length,Depth), GameState):- CurrentPlayer = 2,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             GameState = ([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0). 
%game_over(+GameState, -Winner).
game_over((_,_, _, _, _, _, PlayerOneScore, _), 1):- PlayerOneScore > 2.
game_over((_,_, _, _, _, _, _, PlayerTwoScore), 2):- PlayerTwoScore > 2.    

%display_game(+GameState)
display_game((Game,Length,Depth,_,_,_,_,_)):- getGameImg(Game, Length, _, Depth, GameImg),
                                              drawImage(GameImg).

%valid_moves(+GameState, -ListOfMoves).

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
    move(GameState, (2,1,4,'3'),NewGameState),
  display_game(NewGameState).
    
