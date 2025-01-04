/* Testing.pl */

:- ensure_loaded('./game.pl').

%Initial State 0
initial_state_0((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             GameState = ([], GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, 'right', 0, []).  

%Initial State 1
initial_state_1((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(1,2,4,'4',1),(1,4,4,'2',2),(2,1,2,'7',1),(1,1,1,'2',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1)], GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, 'right', 0, []).  
%Initial State 2
initial_state_2((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(1,2,4,'4',1),(1,4,4,'2',2),(2,1,2,'7',1),(1,1,1,'2',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1), (1,2,3,'4',2)], GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, 'right', 0, []).  

%Initial State 3
initial_state_3((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             initial_pieces(PlayerOneAvailablePieces),
                                             initial_pieces(PlayerTwoAvailablePieces),
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(1,2,4,'4',1),(2,1,2,'3',2),(1,4,4,'2',2),(2,3,4,'1',2),(2,2,4,'5',2),(2,1,4,'7',1),(2,1,3,'8',1),(2,2,3,'4',1),(2,3,3,'1',1),(1,1,3,'5',2),(1,3,4,'3',1), (1,1,4,'6',1), (1,2,3,'4',2)], GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, 'right', 0, []).  

%Initial State 4
initial_state_4((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 2,
                                             %GameState = ([(2,1,4,'2',2), (1,1,4,'4',2), (1,2,4,'3',2)], Length, Depth, Turtles, CurrentPlayer, ['1','2','3','4','5'], ['1','5'], 0, 0, []).  
                                             GameState = ([(2,1,4,'2',2), (1,1,4,'4',2), (1,2,4,'3',2)], GameType, Length, Depth, Turtles, CurrentPlayer, [], [], 0, 0, 'right', 0, []).  

%Initial State 5
initial_state_5((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(1,2,4,'4',2),(2,2,2,'3',2),(2,1,2,'4',2),(1,4,4,'1',2),(2,3,4,'1',2),(2,2,4,'2',2),(2,1,4,'4',1),(2,1,3,'8',1),(2,2,3,'2',1),(2,3,3,'1',1),(1,3,4,'3',1), (1,1,4,'9',1)], GameType, Length, Depth, Turtles, CurrentPlayer, ['5','6','7'], ['5','6','7','8'], 0, 0, 'right', 0, []).  
%Initial State 6
initial_state_6((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(1,2,4,'4',2),(2,3,2,'1',2),(2,2,2,'2',2),(2,1,2,'4',2),(1,4,4,'1',2),(2,3,4,'1',2),(2,2,4,'2',2),(2,1,4,'4',1),(2,1,3,'8',1),(2,2,3,'2',1),(2,3,3,'1',1),(1,3,4,'3',1), (1,1,4,'9',1)], GameType, Length, Depth, Turtles, CurrentPlayer, ['5','6','7'], ['5','6','7','8'], 0, 0, 'right', 0, []).  

%Initial State 7
initial_state_7((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 2,
                                             GameState = ([(1,1,2,'2',1), (1,1,3,'4',2), (1,2,3,'3',2)],GameType,  Length, Depth, Turtles, CurrentPlayer, [], ['1'], 0, 0, 'right', 0, []).  

%Initial State 8
initial_state_8((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(2,2,2,'2',2),(2,1,2,'6',2),(2,3,4,'1',2),(2,2,4,'2',2),(2,1,4,'6',1),(2,1,3,'8',2),(2,2,3,'4',1),(2,3,3,'1',1)], GameType, Length, Depth, Turtles, CurrentPlayer, ['2','5','7', '8','9'], ['4','5','7','9'], 0, 0, 'right', 0, []).  

%Initial State 9
initial_state_9((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(2,3,1,'1',1),(2,2,1,'2',2),(2,1,1,'5',2),(2,3,3,'2',1),(2,2,3,'3',2),(2,1,3,'9',1),(2,1,2,'8',2)], GameType, Length, Depth, Turtles, CurrentPlayer, ['3','4','5','6','7', '8'], ['1','4','6','7','9'], 0, 0, 'right', 0, []).  
%Initial State 10
initial_state_10((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             %GameState = ([(1,3,4,'2',1),(1,2,4,'3',2),(1,1,4,'4',1),(2,1,2,'1',1),(1,1,1,'2',1),(1,1,3,'5',2)], Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, []).
                                             GameState = ([(2,3,1,'1',1),(2,2,1,'2',2),(2,1,1,'5',2),(2,3,3,'2',1),(2,2,3,'3',2),(2,1,3,'9',1),(2,1,2,'8',2),(2,2,2,'5',1),(2,3,2,'1',2)], GameType, Length, Depth, Turtles, CurrentPlayer, ['3','4','6','7', '8'], ['4','6','7','9'], 0, 0, 'right', 0, []).  

%Initial State 11
initial_state_11((GameType,Length,Depth, Turtles), GameState):- CurrentPlayer = 1,
                                             GameState = ([(1,1,1,'5',1),(1,2,1,'4',1),(1,3,1,'3',1),(1,4,1,'2',1),(1,5,1,'1',1)], GameType, Length, Depth, Turtles, CurrentPlayer, ['3','4','6','7', '8'], ['4','6','7','9'], 0, 0, 'right', 0, []).  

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
    GameConfig = ('H'-'H', 2, 4),
    initial_state_3(GameConfig, (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)),
    display_game((Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)),
    MovingTurtle = (2, 1, 1, '7', 1), % Define the turtle being moved
    TargetX = 2, % Define the target X position
    TargetZ = 2, % Define the target Z position
    evaluate_valid_move(Game, TargetX, TargetZ, MovingTurtle, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle),
    print_evaluate_valid_move(MovingTurtle, TargetX, TargetZ, TargetWeight, LandingHeight, StackWeightAbove, StackPiecesAbove, TargetStackPieces, FoundTurtle).


% print_valid_moves/1
% Displays all possible moves in a user-friendly way.
% Parameters:
% - MovesList: List of moves to display.
print_valid_moves(_, []) :-
    format("No valid moves available.~n", []).

print_valid_moves(GameState, [Move | Rest]) :-
nl,
    Move = ((X, Y, Z, Piece, Player)-(NewX, NewHeight, NewZ, Piece, Player), _),
    format("Player ~w can move turtle ~w from (X: ~w, Y: ~w, Z: ~w) to (X: ~w, Height: ~w, Z: ~w).~n",
           [Player, Piece, X, Y, Z, NewX, NewHeight, NewZ]),
    % Apply the move to get the new game state
   % move(GameState, Move, NewGameState),
    % Display the new game state
    %print_move(NewGameState),
    % Print the remaining valid moves
    print_valid_moves(GameState, Rest).


% test_valid_moves/0
% Tests the valid_moves predicate and prints all valid moves.
test_valid_moves :-
    % Initialize game configuration
    GameConfig = ('H'-'H', 2, 4),
    initial_state_8(GameConfig, GameState),
    display_game(GameState),
    % Find all possible moves for the current player
    valid_moves(GameState, ListOfMoves),
    % Display the moves
    print_valid_moves(GameState, ListOfMoves).


% print_move/1
% Displays the new game state in a user-friendly way, including the last moves made.
% Parameters:
% - GameState: The resulting game state after a move.
print_move((Game, _, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, _, _, OldGame)) :-
    format("Game State After Move:~n", []),
    format("Board: ~w~n", [Game]),
    format("Board Dimensions - Length: ~w, Depth: ~w~n", [Length, Depth]),
    format("Current Player: ~w~n", [CurrentPlayer]),
    format("Player 1 Available Pieces: ~w~n", [PlayerOneAvailablePieces]),
    format("Player 2 Available Pieces: ~w~n", [PlayerTwoAvailablePieces]),
    format("Scores - Player 1: ~w, Player 2: ~w~n", [PlayerOneScore, PlayerTwoScore]),
    format("Last Game Board Moves: ~w~n", [OldGame]).


% test_move/0
% Tests the move predicate by attempting specific moves and displaying the result.
test_move :-
    % Initialize game configuration
    GameConfig = ('H'-'H', 2, 4),
    initial_state_11(GameConfig, 
        (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)),

    % Display the initial game state
    display_game((Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)),

    % Define a specific move (from outside the board to a valid position)
    % Move = ((1, 1, 1, '2', CurrentPlayer)-(2, 1, 1, '2', CurrentPlayer), 'direct'),
    %Initial State 3
    %Move = ((2, 1, 4, '7', CurrentPlayer)-(2, 2, 3, '7', CurrentPlayer), 'direct'),
    % Move = ((2, 1, 4, '2', CurrentPlayer)-(3, 1, 4, '2', CurrentPlayer), 'direct'),
    %Move = ((1, 1, 1, '2', CurrentPlayer)-(2, 2, 1, '2', CurrentPlayer), 'direct'),
    % Move = ((0, 0, 0, '5', 1)-(1, 1, 1, '5', 1), 'direct'),

    %Initial state 5
    %Move = ((1, 1, 4, '9', 1)-(2, 1, 4, '9', 1), 'direct'),
    %Intial state 6
    % Move = ((2,1,4,'4',1)-(2,2,3,'4',1), 'direct'),

    %Initial state 7
    % Move = ((1,1,3,'4',2)-(1,1,4,'4',2), 'direct'),
    %Move = ((0,0,0,'1', 2)-(1,1,1,'1',2), 'direct'),

    %Initial State 8
    %Move = ((2,2,3,'4', 1)-(2,2,4,'4',1), 'direct'),
    %Move = ((2,1,2,'6', 2)-(2,2,3,'6',2), 'direct'),
    %Move = ((2,1,4,'6', 1)-(2,2,3,'6',1), 'direct'),
    %Move = ((2,1,4,'6', 1)-(2,1,5,'6',1), 'direct'),

    %Initial State 9
    %Move = ((2,1,3,'9', 1)-(2,1,2,'9',1), 'direct'),

    %Initial State 10
    %Move = ((0,0,0,'8', 1)-(2,1,1,'8',1), 'direct'),

    %Initial State 11
    Move = ((1,5,1,'1', 1)-(2,1,1,'1',1), 'direct'),

    % Attempt the move
    (move((Game,GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame), 
          Move, NewGameState) ->
        % Print success message and display the new game state
        format("Move was successful: ~w~n", [Move]),
        print_move(NewGameState),
        display_game(NewGameState)

    ;
        % Print error message if the move is invalid
        format("Move was invalid: ~w~n", [Move])
    ).


% test_moves/0
% Tests a sequence of moves on a local list variable and updates the game state accordingly.
test_moves :-
    % Initialize game configuration
    GameConfig = ('H'-'H', 2, 4),
    initial_state_8(GameConfig, 
        (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)),

    % Display the initial game state
    format("Initial Game State:~n", []),
    display_game((Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)),

    % Define the sequence of moves
    %Initial State 7
    Moves = [
        %Initial State 7
        %((0, 0, 0, '1', 2)-(1, 1, 1, '1', 2), 'direct'),
        %((1, 1, 2, '2', 1)-(1, 1, 1, '2', 1), 'direct')

        %Initial State 8
        ((0, 0, 0, '9', 1)-(2, 1, 1, '9', 1), 'direct'),
        ((0, 0, 0, '4', 2)-(1, 1, 4, '4', 2), 'direct'),
        ((2, 1, 1, '9', 1)-(2, 1, 2, '9', 1), 'direct')
    ],

    % Process the sequence of moves
    apply_moves(Moves, (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, OldGame)).

% apply_moves/2
% Applies a sequence of moves to the game state.
% Parameters:
% - Moves: List of moves to apply.
% - GameState: Current state of the game.
apply_moves([], GameState) :-
    % No more moves to process, display the final game state
    format("All moves applied successfully. Final Game State:~n", []),
    display_game(GameState).

apply_moves([Move | RestMoves], GameState) :-
    format("Attempting move: ~w~n", [Move]),
    (   move(GameState, Move, NewGameState) ->
        % Move succeeded, print success message and proceed with the next move
        format("Move succeeded: ~w~n", [Move]),
        print_move(NewGameState),

        % Evaluate and display value for each player
        value(NewGameState, 1, Value1),
        value(NewGameState, 2, Value2),
        format("Value for Player 1: ~w~n", [Value1]),
        format("Value for Player 2: ~w~n", [Value2]),

        apply_moves(RestMoves, NewGameState)
    ;   % Move failed, print error message and stop processing
        format("Move failed: ~w~n", [Move])
    ).

% test_choose_move/0
% Tests the choose_move predicate by simulating a game state and prompting user input.
test_choose_move :-
    % Initialize game configuration
    GameConfig = ('H'-'H', 2, 4),
    initial_state_8(GameConfig, GameState),
    display_game(GameState),
    % Find and print all valid moves
    valid_moves(GameState, ListOfMoves),
    print_valid_moves(GameState, ListOfMoves),
    % Allow user to choose a move
    choose_move(GameState, 1, Move),
    format("Chosen move: ~w~n", [Move]).


% Test cases
run_tests :-
    % Test 1: Human player
    GameConfig1 = ('H'-'H', 2, 4),
    initial_state(GameConfig1, GameState1),
    (is_human(GameState1) -> write('Test 1: Human player: true'), nl; write('Test 1: Human player: false'), nl),
    (level(GameState1, Level1) -> write('Test 1: AI level: '), write(Level1), nl; write('Test 1: AI level: none'), nl),

    % Test 2: AI level 1
    GameConfig2 = ('AI1'-'H', 2, 4),
    initial_state(GameConfig2, GameState2),
    (is_human(GameState2) -> write('Test 2: Human player: true'), nl; write('Test 2: Human player: false'), nl),
    (level(GameState2, Level2) -> write('Test 2: AI level: '), write(Level2), nl; write('Test 2: AI level: none'), nl),

    % Test 3: AI level 2
    GameConfig3 = ('AI2'-'H', 2, 4),
    initial_state(GameConfig3, GameState3),
    (is_human(GameState3) -> write('Test 3: Human player: true'), nl; write('Test 3: Human player: false'), nl),
    (level(GameState3, Level3) -> write('Test 3: AI level: '), write(Level3), nl; write('Test 3: AI level: none'), nl).