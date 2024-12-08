:- ensure_loaded('./view.pl').

%play :- getGameImg([], 2, _, 4, Img), drawImage(Img).

example :- getGameImg([(1,1,4,'4',1),(1,2,4,'3',2),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], 2, _, 4, Img), drawImage(Img).

initial_pieces(Pieces):- Pieces = ['1','2','3','4','5'].

%GameConfig = (GameType, Length, Depth)
%GameState = (Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)
initial_state((_,Length,Depth), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             GameState = ([], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0). 
%game_over(+GameState, -Winner).
game_over((_,_, _, _, _, _, PlayerOneScore, _), 1):- PlayerOneScore > 2.
game_over((_,_, _, _, _, _, _, PlayerTwoScore), 2):- PlayerTwoScore > 2.    

%display_game(+GameState)
display_game((Game,Length,Depth,_,_,_,_,_)):- getGameImg(Game, Length, _, Depth, GameImg),
                                              drawImage(GameImg).

%valid_moves(+GameState, -ListOfMoves).


play :- GameConfig = ('H/H',2,4),
            initial_state(GameConfig, GameState),
            display_game(GameState),
    ( game_over(GameState, Winner) ->
        ( write('Game over. Winner: '), write(Winner), nl )
    ; write('Game continues.'), nl
    ).
    
