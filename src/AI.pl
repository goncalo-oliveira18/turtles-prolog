:- ensure_loaded('./movement.pl').
/* AI.pl */

% Base case: if depth is 0 or node is terminal, return heuristic value
minimax(GameState, _, 0, _, Value-none) :-
    GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _, _),
    switch_player(CurrentPlayer, Player),
    value(GameState, Player, Value), !.
minimax(GameState, [], _, _, Value-none) :-
    GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _, _),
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
    GameState = (Game, _, _, Depth, _, _, PlayerOneAvailable, _, PlayerOneScore, PlayerTwoScore, _, _, _, _),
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
    GameState = (Game, _, _, Depth, _, _, _, PlayerTwoAvailable, PlayerOneScore, PlayerTwoScore, _, _, _, _),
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