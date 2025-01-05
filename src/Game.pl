/* Game.pl */

:- ensure_loaded('./utils.pl').
:- ensure_loaded('./view.pl').
:- ensure_loaded('./ai.pl').
:- use_module(library(random)).

initial_pieces(N, Pieces) :- initial_pieces(N, [], Pieces).
initial_pieces(0, Result, Result).
initial_pieces(N, Pieces, Result) :-
    DecN is (N - 1),
    number_chars(N, NCodes),
    atom_chars(NStr, NCodes),
    initial_pieces(DecN, [NStr|Pieces], Result).

%GameConfig = (GameType, Length, Depth, Turtles, WaitAI)
%GameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, Slice, WaitAI, OldGame)
%View = 'right' or 'left'
initial_state((GameType,Length,Depth,Turtles,WaitAI), GameState) :-
    if_then(var(WaitAI), (WaitAI = false)),
    CurrentPlayer = 1,
    initial_pieces(Turtles, PlayerOneAvailablePieces),
    initial_pieces(Turtles, PlayerTwoAvailablePieces),
    GameState = ([], GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, 0, 0, 'right', 0, WaitAI, []).  

%game_over(+GameState, -Winner).
game_over((_, _, _, _, _, _, _, _, PlayerOneScore, _, _, _, _, _), 1):- PlayerOneScore > 2.
game_over((_, _, _, _, _, _, _, _, _, PlayerTwoScore, _, _, _, _), 2):- PlayerTwoScore > 2.    

%display_game(+GameState)
display_game((Game, _,Length,Depth, _,CurrentPlayer,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore,View,Slice,_,_)):- 
    Slice > Length,
    getGameImg(Game, Length, _, Depth, CurrentPlayer, View, 0, GameImg),
    drawImage(GameImg),
    drawGameState(CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore).

display_game((Game, _,Length,Depth, _,CurrentPlayer,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore,View,Slice,_,_)):- 
    Slice < 1,
    getGameImg(Game, Length, _, Depth, CurrentPlayer, View, 0, GameImg),
    drawImage(GameImg),
    drawGameState(CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore).

display_game((Game, _, Length,Depth, _,CurrentPlayer,PlayerOneAvailablePieces,PlayerTwoAvailablePieces,PlayerOneScore,PlayerTwoScore,View,Slice,_,_)):- 
    include(match_x(Slice), Game, FilteredGame),
    getGameImg(FilteredGame, Length, _, Depth, CurrentPlayer, View, Slice, GameImg),
    drawImage(GameImg),
    drawGameState(CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore).

% Match a single element if its X equals Slice
match_x(Slice, (X, _, _, _, _)) :- X =:= Slice.


% Prompt the user until a valid option is entered, only checks first letter
% read_valid_option_first_char(ValidOptions, Prompt, SelectedOption)
% - ValidOptions: Only lower case single letters, ex.: ['a','b'].
read_valid_option_first_char(ValidOptions, Prompt, SelectedOption) :-
    repeat,
    write(Prompt),
    get_char(Input),
    skip_line,
    char_to_lower(Input, Option),
    if_then_else(
        member(Option, ValidOptions),
        (nth1(SelectedOption, ValidOptions, Option), !),
        (write('Option not valid. Please try again.'), nl, fail)
    ).

% Prompt the user until a valid number (1-99) is entered
% read_valid_number(Prompt, SelectedNumber)
read_valid_number(Min, Max, Prompt, SelectedNumber) :-
    repeat,
    write(Prompt),
    read_line(InputCodes),
    if_then_else(
        (catch(number_codes(Number, InputCodes), _, false), valid_number(Min, Max, Number)),
        (SelectedNumber = Number, !),
        (write('Number not valid. Please enter a number between '), write(Min), write(' and '), write(Max), write('.'), nl, fail)
    ).

% Validate that the number is in the range Min to Max
valid_number(Min, Max, Number) :-
    integer(Number),
    Number >= Min,
    Number =< Max.

% Converts a single letter char to lower case
% char_to_lower(Char, Lower case char)
char_to_lower(Char, Char) :- 
    char_code('a', A),
    char_code(Char, Code),
    char_code('z', Z),
    A =< Code,
    Code =< Z, !.

char_to_lower(Char, Lower) :-
    char_code('a', LowerA),
    char_code('A', A),
    char_code(Char, Code),
    char_code('Z', Z),
    A =< Code,
    Code =< Z,
    LowerCode is (Code - A + LowerA),
    char_code(Lower, LowerCode), !.

char_to_lower(Char, Char).

play :-
    getMainMenuImg(Img),
    drawImage(Img),
    read_valid_option_first_char(['p','h','q'], 'What do you want to do?: ', Option),
    player_menu_1(Option), !.

% Handles and displays the player menu selection for player 1
player_menu_1(3) :- !.
player_menu_1(2) :-
    getRulesImg(Img),
    drawImage(Img),
    write('Press ENTER to go back to main menu: '),
    skip_line,
    !, play.
player_menu_1(1) :-
    getPlayerMenuImg('1', Img),
    drawImage(Img),
    read_valid_option_first_char(['h','c'], 'Choose player 1: ', Option),
    player_menu_2(Option), !.

% Handles and displays the player menu selection for player 2
player_menu_2(2) :- 
    read_valid_option_first_char(['1','2','3'], 'Choose player 1 dificulty level (1 - 3): ', Option),
    Player1 is (Option + 2),
    player_menu_2(Player1), !.

player_menu_2(Player1) :-
    getPlayerMenuImg('2', Img),
    drawImage(Img),
    read_valid_option_first_char(['h','c'], 'Choose player 2: ', Option),
    board_menu(Player1, Option, (2-4), 5, true), !.

% Handles and displays the game configuration menu selection
board_menu(Player1, 2, Size, Turtles, WaitAI) :-
    read_valid_option_first_char(['1','2','3'], 'Choose player 2 dificulty level (1 - 3): ', Option),
    Player2 is (Option + 2),
    board_menu(Player1, Player2, Size, Turtles, WaitAI), !.

board_menu(Player1, Player2, Size, Turtles, WaitAI) :-
    getBoardMenuImg(Player1, Player2, Size, Turtles, WaitAI, Img),
    drawImage(Img),
    if_then_else(
        (Player1 = 1, Player2 = 1),
        (Options = ['s','b','t']),
        (Options = ['s','b','t','p'])
    ),
    read_valid_option_first_char(Options, 'What do you want to do?: ', Option), !,
    start_game(Player1, Player2, Size, Turtles, WaitAI, Option).

% Requests and changes the board size
set_board_size(Player1, Player2, (Length-Depth), Turtles, WaitAI) :-
    number_chars(Length, LengthCodes),
    atom_chars(LengthStr, LengthCodes),
    atom_concat('Set board length (left to right) (current = ', LengthStr, TempStr1),
    atom_concat(TempStr1, '): ', LengthPrompt),
    number_chars(Depth, DepthCodes),
    atom_chars(DepthStr, DepthCodes),
    atom_concat('Set board depth (front to back) (current = ', DepthStr, TempStr2),
    atom_concat(TempStr2, '): ', DepthPrompt),
    read_valid_number(1, 99, LengthPrompt, NewLength),
    read_valid_number(1, 99, DepthPrompt, NewDepth), !,
    board_menu(Player1, Player2, (NewLength-NewDepth), Turtles, WaitAI).

% Requests and changes the starting number of turtles
set_turtles_number(Player1, Player2, Size, Turtles, WaitAI) :-
    number_chars(Turtles, TurtlesCodes),
    atom_chars(TurtlesStr, TurtlesCodes),
    atom_concat('Set the number of turtles that each player has (current = ', TurtlesStr, TempStr1),
    atom_concat(TempStr1, '): ', TurtlesPrompt),
    read_valid_number(3, 99, TurtlesPrompt, NewTurtles), !,
    board_menu(Player1, Player2, Size, NewTurtles, WaitAI).

% Handles initializing the game or changing state of the game configuration menu
start_game(Player1, Player2, Size, Turtles, true, 4) :- board_menu(Player1, Player2, Size, Turtles, false).
start_game(Player1, Player2, Size, Turtles, false, 4) :- board_menu(Player1, Player2, Size, Turtles, true).
start_game(Player1, Player2, Size, Turtles, WaitAI, 3) :- set_turtles_number(Player1, Player2, Size, Turtles, WaitAI).
start_game(Player1, Player2, Size, Turtles, WaitAI, 2) :- set_board_size(Player1, Player2, Size, Turtles, WaitAI).
start_game(Player1, Player2, (Length-Depth), Turtles, WaitAI, 1) :-
    get_player_type_string(Player1, Player1Str),
    get_player_type_string(Player2, Player2Str),
    GameConfig = (Player1Str-Player2Str, Length, Depth, Turtles, WaitAI),
    initial_state(GameConfig, GameState),
    display_game(GameState), !,
    game_cycle(GameState).

% Converts the player type index to a string of the type
% - 1 = H, 3 = AI1, 4 = AI2, 5 = AI3
get_player_type_string(1, 'H').
get_player_type_string(3, 'AI1').
get_player_type_string(4, 'AI2').
get_player_type_string(5, 'AI3').

winner_screen((_, Player1-Player2, _, _, _, 1, _, _, _, _, _, _, _, _), 1) :-
    getWinnerImg(Player1, Player2, 1, Img),
    drawImage(Img),
    nl,
    write('Winner: 1'), nl.

winner_screen((_, Player2-Player1, _, _, _, 2, _, _, _, _, _, _, _, _), 1) :-
    getWinnerImg(Player1, Player2, 1, Img),
    drawImage(Img),
    nl,
    write('Winner: 1'), nl.

winner_screen((_, Player1-Player2, _, _, _, 1, _, _, _, _, _, _, _, _), 2) :-
    getWinnerImg(Player2, Player1, 2, Img),
    drawImage(Img),
    nl,
    write('Winner: 2'), nl.

winner_screen((_, Player2-Player1, _, _, _, 2, _, _, _, _, _, _, _, _), 2) :-
    getWinnerImg(Player2, Player1, 2, Img),
    drawImage(Img),
    nl,
    write('Winner: 2'), nl.

% Main game cycle
game_cycle(GameState):-
    game_over(GameState, Winner), !,
    winner_screen(GameState, Winner).

game_cycle(GameState):-
    level(GameState, Level),
    choose_move(GameState,Level, Move),
    move(GameState, Move, NewGameState),
    display_game(NewGameState), !,
    game_cycle(NewGameState).

game_cycle(_GameState):-
    write('No more moves available: DRAW'), nl.

% choose_move/3
% Allows the player to choose a move from valid moves.
% Parameters:
% - GameState: Current game state as a tuple.
% - Level: Used for AI levels).
% - Move: The move chosen by the player.
choose_move(GameState, _, Move) :-
    is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),
    (\+ ListOfMoves = []),

    select_view_or_move(GameState, ListOfMoves, Move).

choose_move(GameState, 1, Move) :-
    \+is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),
    (\+ ListOfMoves = []),
    random_select(Move, ListOfMoves, _),
    display_AI_move(Move, GameState).

choose_move(GameState, 2, BestMove) :-
    \+is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),
    (\+ ListOfMoves = []),

    % Evaluate each move and select the best one
    findall(Value-Move,
            (member(Move, ListOfMoves),
             move(GameState, Move, NewGameState),
             GameState = (_, _, _, _, _, CurrentPlayer, _, _, _, _, _, _, _, _),
             value(NewGameState, CurrentPlayer, Value)),
            MovesWithValues),

    % Sort moves by value and select the best move
    keysort(MovesWithValues, SortedMoves),
    reverse(SortedMoves, [_-BestMove|_]),
    display_AI_move(BestMove, GameState).

choose_move(GameState, 3, BestMove) :-
    \+is_human(GameState),
    % Get all valid moves
    valid_moves(GameState, ListOfMoves),
    (\+ ListOfMoves = []),
    minimax(GameState, ListOfMoves, 3, true, _Value-BestMove),
    display_AI_move(BestMove, GameState).

% Handles and displays the in game menu
select_view_or_move(GameState, ListOfMoves, Move) :-
    write('(V) to change the game view'), nl,
    write('or'), nl,
    write('Select the turtle you wish to move: '),
    peek_char(Char),
    char_to_lower(Char, LowerChar),
    if_then_else(
        (LowerChar = 'v'),
        change_view(GameState, ListOfMoves, Move),
        select_valid_move(GameState, ListOfMoves, Move)
    ).

% Handles and displays the view change menu
change_view(GameState, ListOfMoves, Move) :-
    skip_line,
    write('1: Right'), nl,
    write('2: Left'), nl,
    write('3: Sliced column'), nl,
    write('4: All columns'), nl,
    write('5: Cancel'), nl,
    read_valid_number(1, 5, 'What view do you want?: ', Option),

    get_new_gamestate_view(Option, GameState, NewGameState),

    display_game(NewGameState), !,
    select_view_or_move(NewGameState, ListOfMoves, Move).

% Gets the NewGameState for the respective view option
get_new_gamestate_view(1, (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, _View, Slice, WaitAI, OldGame), NewGameState) :-
    NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'right', Slice, WaitAI, OldGame).

get_new_gamestate_view(2, (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, _View, Slice, WaitAI, OldGame), NewGameState) :-
    NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, 'left', Slice, WaitAI, OldGame).

get_new_gamestate_view(3, (Game, GameType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _Slice, WaitAI, OldGame), NewGameState) :-
    read_valid_number(1, Length, 'Choose the column to view: ', SelectedNumber),
    NewGameState = (Game, GameType, Length, Depth, Turtles, 1, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, SelectedNumber, WaitAI, OldGame).

get_new_gamestate_view(3, (Game, GameType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _Slice, WaitAI, OldGame), NewGameState) :-
    read_valid_number(1, Length, 'Choose the column to view: ', SelectedNumber),
    NewSlice is (Length - SelectedNumber + 1),
    NewGameState = (Game, GameType, Length, Depth, Turtles, 2, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, NewSlice, WaitAI, OldGame).

get_new_gamestate_view(4, (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, _Slice, WaitAI, OldGame), NewGameState) :-
    NewGameState = (Game, GameType, Length, Depth, Turtles, CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore, View, 0, WaitAI, OldGame).

get_new_gamestate_view(5, NewGameState, NewGameState).

% Handles and displays the select move menu
select_valid_move(GameState, ListOfMoves, Move) :-
    GameState = (_, _, Length, _, Turtles, _, _, _, _, _, _, _, _, _),
    repeat,
    read_valid_number(1, Turtles, '', SelectedNumber),
    int_to_char(SelectedNumber, CharNumber),
    
    or(member(((_, _, _, CharNumber, _)-(_, _, _, CharNumber, _),_), ListOfMoves), (write('No valid moves for this turtle.'), nl, fail)),
    
    include(match_block(CharNumber), ListOfMoves, BlockMoves),
    nl,
    display_moves(BlockMoves, Length, 1), !,
    length(BlockMoves, NumMoves),
    Max is (NumMoves + 1),
    read_valid_number(1, Max, 'Choose a move by entering the corresponding number: ', MoveNumber),
    if_then_else(
        (\+ (MoveNumber = Max)),
        nth1(MoveNumber, BlockMoves, Move),
        (nl, select_view_or_move(GameState, ListOfMoves, Move))
    ), !.

% Auxiliary to filter moves based on Block
match_block(Block, ((_, _, _, Block, _)-(_, _, _, Block, _),_)).

% get_move_Str/2
% Gets the string for the player to read in atom form of the given move.
get_move_Str(((X1, _, D1, _, 1)-(X2, _, _, Block, 1), _), _, MoveStr) :- 
    X1 < 1,
    D1 < 1,
    atom_concat('Hatch turtle ', Block, TempStr1),
    atom_concat(TempStr1, ' to column ', TempStr2),
    int_to_char(X2, X2Str),
    atom_concat(TempStr2, X2Str, MoveStr).
get_move_Str(((X1, _, D1, _, 2)-(X2, _, _, Block, 2), _), Length, MoveStr) :- 
    X1 < 1,
    D1 < 1,
    atom_concat('Hatch turtle ', Block, TempStr1),
    atom_concat(TempStr1, ' to column ', TempStr2),
    NewX2 is (Length - X2 + 1),
    int_to_char(NewX2, X2Str),
    atom_concat(TempStr2, X2Str, MoveStr).
get_move_Str(((X1, _, _, _, 1)-(X2, _, _, _, 1), _), _, 'Move Left') :- X1 > X2.
get_move_Str(((X1, _, _, _, 1)-(X2, _, _, _, 1), _), _, 'Move Right') :- X1 < X2.
get_move_Str(((_, _, D1, _, 1)-(_, _, D2, _, 1), _), _, 'Move Backwards') :- D1 > D2.
get_move_Str(((_, _, D1, _, 1)-(_, _, D2, _, 1), _), _, 'Move Forward') :- D1 < D2.
get_move_Str(((X1, _, _, _, 2)-(X2, _, _, _, 2), _), _, 'Move Right') :- X1 > X2.
get_move_Str(((X1, _, _, _, 2)-(X2, _, _, _, 2), _), _, 'Move Left') :- X1 < X2.
get_move_Str(((_, _, D1, _, 2)-(_, _, D2, _, 2), _), _, 'Move Forward') :- D1 > D2.
get_move_Str(((_, _, D1, _, 2)-(_, _, D2, _, 2), _), _, 'Move Backwards') :- D1 < D2.

% display_moves/3
% Displays all valid moves with an index.
% Parameters:
% - Moves: List of moves.
% - Length: Length of the board.
% - Index: Starting index.
display_moves([], _, 1) :- write('No valid moves for this turtle.'), nl, !, fail.
display_moves([], _, Index) :- write(Index), write(': Cancel'), nl.
display_moves([Move | Rest], Length, Index) :-
    get_move_Str(Move, Length, MoveStr),
    write(Index), write(': '), write(MoveStr), nl,
    NextIndex is Index + 1,
    display_moves(Rest, Length, NextIndex).

% To get the number level of the given player
level((_, 'H'-_, _, _, _, _, _, _, _, _, _, _, _, _), 0).
level((_, 'AI1'-_, _, _, _, _, _, _, _, _, _, _, _, _), 1).
level((_, 'AI2'-_, _, _, _, _, _, _, _, _, _, _, _, _), 2).
level((_, 'AI3'-_, _, _, _, _, _, _, _, _, _, _, _, _), 3).

% is_human receives a GameState and determines if the left element of GameType is 'H'
is_human((_, 'H'-_, _, _, _, _, _, _, _, _, _, _, _, _)).
