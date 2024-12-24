:- ensure_loaded('./game.pl').

%Initial State 1
initial_state_1((_,Length,Depth), GameState):- CurrentPlayer = 2,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).
                                             GameState = ([(1,2,4,'4',1),(1,4,4,'2',2),(2,1,2,'7',1),(1,1,1,'2',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).  
%Initial State 2
initial_state_2((_,Length,Depth), GameState):- CurrentPlayer = 2,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).
                                             GameState = ([(1,2,4,'4',1),(1,4,4,'2',2),(2,1,2,'7',1),(1,1,1,'2',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1), (1,2,3,'4',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).  


% print_evaluate_valid_move/9
% Prints the variables of evaluate_valid_move in a user-friendly format, including the move being tested.
print_evaluate_valid_move(MovingTurtle, TargetX, TargetZ, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces) :-
    format("Evaluation of the Move:~n", []),
    format(" - Moving Turtle: ~w~n", [MovingTurtle]),
    format(" - Target Position: (X: ~w, Z: ~w)~n", [TargetX, TargetZ]),
    format(" - Target Weight: ~w~n", [TargetWeight]),
    format(" - Landing Height: ~w~n", [LandingHeight]),
    format(" - Total Weight Above Turtle: ~w~n", [StackWeightAbove]),
    format(" - Pieces Above Turtle: ~w~n", [StackPiecesAbove]),
    format(" - Target Stack Pieces: ~w~n", [TargetStackPieces]),
    nl.

test_evaluate_valid_move :-
    GameConfig = ('H/H', 2, 4),
    initial_state_2(GameConfig, (Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
    display_game((Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
    MovingTurtle = (1, 1, 3, '5', 2), % Define the turtle being moved
    TargetX = 2, % Define the target X position
    TargetZ = 3, % Define the target Z position
    evaluate_valid_move(Game, TargetX, TargetZ, MovingTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces),
    print_evaluate_valid_move(MovingTurtle, TargetX, TargetZ, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces).
