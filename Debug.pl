:- ensure_loaded('./game.pl').

%Initial State 0
initial_state_0((_,Length,Depth), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             GameState = ([], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).  

%Initial State 1
initial_state_1((_,Length,Depth), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).
                                             GameState = ([(1,2,4,'4',1),(1,4,4,'2',2),(2,1,2,'7',1),(1,1,1,'2',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).  
%Initial State 2
initial_state_2((_,Length,Depth), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).
                                             GameState = ([(1,2,4,'4',1),(1,4,4,'2',2),(2,1,2,'7',1),(1,1,1,'2',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1), (1,2,3,'4',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).  

%Initial State 3
initial_state_3((_,Length,Depth), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).
                                             GameState = ([(1,2,4,'4',1),(2,1,2,'2',2),(2,1,2,'1',2),(1,4,4,'2',2),(2,3,4,'1',2),(2,2,4,'5',2),(2,1,4,'7',1),(2,1,3,'8',1),(2,2,3,'4',1),(2,3,3,'1',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1), (1,2,3,'4',2)], Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0).  


% print_evaluate_valid_move/9
% Prints the variables of evaluate_valid_move in a user-friendly format, including the move being tested.
print_evaluate_valid_move(MovingTurtle, TargetX, TargetZ, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle) :-
    format("Evaluation of the Move:~n", []),
    format(" - Moving Turtle: ~w~n", [MovingTurtle]),
    format(" - Turtle Found: ~w~n", [FoundTurtle]),
    format(" - Target Position: (X: ~w, Z: ~w)~n", [TargetX, TargetZ]),
    format(" - Target Weight: ~w~n", [TargetWeight]),
    format(" - Landing Height: ~w~n", [LandingHeight]),
    format(" - Total Weight Above Turtle: ~w~n", [StackWeightAbove]),
    format(" - Pieces Above Turtle: ~w~n", [StackPiecesAbove]),
    format(" - Target Stack Pieces: ~w~n", [TargetStackPieces]),
    nl.

test_evaluate_valid_move :-
    GameConfig = ('H/H', 2, 4),
    initial_state_3(GameConfig, (Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
    display_game((Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
    MovingTurtle = (2, 1, 1, '7', 1), % Define the turtle being moved
    TargetX = 2, % Define the target X position
    TargetZ = 2, % Define the target Z position
    evaluate_valid_move(Game, TargetX, TargetZ, MovingTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle),
    print_evaluate_valid_move(MovingTurtle, TargetX, TargetZ, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).


% print_valid_moves/1
% Displays all possible moves in a user-friendly way.
% Parameters:
% - MovesList: List of moves to display.
print_valid_moves([]) :-
    format("No valid moves available.~n", []).
print_valid_moves([Move | Rest]) :-
    Move = (X, Y, Z, Piece, Player)-(NewX, NewHeight, NewZ, Piece, Player),
    format("Player ~w can move turtle ~w from (X: ~w, Y: ~w, Z: ~w) to (X: ~w, Height: ~w, Z: ~w).~n",
           [Player, Piece, X, Y, Z, NewX, NewHeight, NewZ]),
    print_valid_moves(Rest).

% test_valid_moves/0
% Tests the valid_moves predicate and prints all valid moves.
test_valid_moves :-
    % Initialize game configuration
    GameConfig = ('H/H', 2, 4),
    initial_state_0(GameConfig, (Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
    display_game((Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
    % Find all possible moves for the current player
    valid_moves((Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), ListOfMoves),
    % Display the moves
    print_valid_moves(ListOfMoves).


% test_move/0
% Tests the move predicate by attempting a specific move and displaying the result.
test_move :-
    % Initialize game configuration
    GameConfig = ('H/H', 2, 4),
    initial_state_1(GameConfig, (Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
          display_game((Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)),
    % Define a specific move
     Move = (1, 1, 1, '2', CurrentPlayer)-(2, 1, 1, '2', CurrentPlayer),
   % Move = (1, 3, 4, '3', CurrentPlayer)-(2, 1, 4, '3', CurrentPlayer),
   % Move = (2, 1, 4, '7', CurrentPlayer)-(2, 2, 3, '7', CurrentPlayer),
    % Attempt the move
    (move((Game, Length, Depth, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore), Move, NewGameState) ->
        % Display the result if the move is successful
        format("Move was successful: ~w~n", [Move]),
        display_game(NewGameState)
    ;
        % Display an error message if the move is invalid
        format("Move was invalid: ~w~n", [Move])
    ).
