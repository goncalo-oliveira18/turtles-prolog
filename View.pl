/*
   + -------- +
  /    4     /|
 + -------- + |
 |          |4|
 |    4     | +
 |          |/
 + -------- +


   + ------ +
  /   4    /|
 + ------ + |
 |        |4|
 |   4    | +
 |        |/
 + ------ +


       ____________
     /            /|
   /     n      /  |
 /___________ /    |
|            |     |
|            |  n  |
|            |     |
|     n      |     |
|            |    /
|            |  /
|____________|/

7 * 5 + 4 + 3 * 4 = 51

[L or R, Depth, altura]

*/
:- use_module(library(lists)).

% generate_list(+Length, +Elem, -List)
% Generates a list with Elem of the given length
generate_list(Length, _, []) :- Length =< 0.
generate_list(Length, Elem, [Elem|R]) :- L is (Length - 1), generate_list(L, Elem, R).

% overlap(+List1, +List2, +Offset, -Result)
/*  Overlap two lists,
    first list over the second,
    offset of the first list on the second,
    the blank space is field with ' ' (space characters),
    the first spaces until a character of the first list are overlaped, (just for the boxes to render correctly).
*/
overlapList(List1, List2, Offset, Result) :-
    Offset >= 0,
    length(List1, Len1),
    length(List2, Len2),
    MiddleLen is (Len1 + Offset),
    Size is (MiddleLen - Len2),
    generate_list(Size, ' ', Spaces),
    append(List2, Spaces, ListBack),
    length(Middle, MiddleLen),
    append(Middle, Remaining, ListBack),
    generate_list(Offset, ' ', Prefix),
    append(Prefix, List1, Partial),
    merge_lists_until_first_char(Partial, Middle, Merged),
    append(Merged, Remaining, Result).

overlapList(List1, List2, Offset, Result) :-
    Offset < 0,
    Size is (0 - Offset),
    generate_list(Size, ' ', Spaces),
    append(Spaces, List2, ListBack),
    overlapList(List1, ListBack, 0, Result).

% merge_lists_until_first_char(List1, List2, Merged)
/*  Helper to merge two lists,
    (second on top of first),
    until the first non-space character in the first list.
*/
merge_lists_until_first_char([], _, []).
merge_lists_until_first_char(L1, [], L1).
merge_lists_until_first_char([H1 | T1], [H2 | T2], [H2 | Merged]) :-
    H1 = ' ',
    merge_lists_until_first_char(T1, T2, Merged).
merge_lists_until_first_char([H1 | T1], [H2 | _], [H2 | T1]) :-
    H1 = '_',
    H2 = '/'.
merge_lists_until_first_char([H1 | T1], [_|_], [H1 | T1]).

% overlap(Img1, Img2, OffsteX, OffsteY, Merged)
/*  Overlap two "images",
    first image over the second,
    offset of the first image on the second,
    the blank space is field with ' ' (space characters).
*/
% Image = ['Line1', 'Line2', 'Line3', ...]
overlap([], [], _, 0, []).

overlap([], [HImg2|TImg2], OffsteX, 0, [HResult|TResult]) :-
    atom_chars(HImg2, List2),
    overlapList([], List2, OffsteX, ListResult),
    atom_chars(HResult, ListResult),
    overlap([], TImg2, OffsteX, 0, TResult).

overlap([HImg1|TImg1], [], OffsteX, 0, [HResult|TResult]) :-
    atom_chars(HImg1, List1),
    overlapList(List1, [], OffsteX, ListResult),
    atom_chars(HResult, ListResult),
    overlap(TImg1, [], OffsteX, 0, TResult).

overlap([HImg1|TImg1], [HImg2|TImg2], OffsteX, 0, [HResult|TResult]) :-
    atom_chars(HImg1, List1),
    atom_chars(HImg2, List2),
    overlapList(List1, List2, OffsteX, ListResult),
    atom_chars(HResult, ListResult),
    overlap(TImg1, TImg2, OffsteX, 0, TResult).

overlap(Img1, Img2, OffsteX, OffsetY, Result) :-
    OffsetY > 0,
    generate_list(OffsetY, '', Spaces),
    append(Spaces, Img2, ImgBack),
    overlap(Img1, ImgBack, OffsteX, 0, Result).

overlap(Img1, Img2, OffsteX, OffsetY, Result) :-
    OffsetY < 0,
    Size is (0 - OffsetY),
    generate_list(Size, '', Spaces),
    append(Spaces, Img1, ImgFront),
    overlap(ImgFront, Img2, OffsteX, 0, Result).

% drawImage(Image)
% Writes the image to the console
% Image = ['Line1', 'Line2', 'Line3', ...]
drawImage([]).
drawImage([HImg|TImg]) :- write(HImg), nl, drawImage(TImg).

% drawGameState(CurrentPlayer, PlayerOneAvailablePieces, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore)
% Writes the Game State to the console
drawGameState(1, _, _, PlayerOneScore, PlayerTwoScore) :-
    write('Player\'s 1 turn to play!'), nl,
    nl,
    write('Your score: '), write(PlayerOneScore), write('/3'), nl,
    write('Player\'s 2 score: '), write(PlayerTwoScore), write('/3'), nl,
    nl.

drawGameState(2, _, _, PlayerOneScore, PlayerTwoScore) :-
    write('Player\'s 2 turn to play!'), nl,
    nl,
    write('Your score: '), write(PlayerTwoScore), write('/3'), nl,
    write('Player\'s 1 score: '), write(PlayerOneScore), write('/3'), nl,
    nl.

display_AI_move(Move, GameState) :-
    Move = ((X1, _, D1, Block, _)-(_, _, _, _, _),_),
    GameState = (_, _, Length, _, _, _, _, _, _, _, _, _),
    write('I will '),
    get_move_Str(Move, Length, MoveStr),
    write(MoveStr),
    (
        (X1 = 0, D1 = 0)
        ; write(' turtle '), write(Block)
    ),
    nl, !.

/*  Helper to sort,
    from high to low Depth,
    then from low to high height,
    then from low to high X.
*/
pivoting(_, [], [], [], _, _).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G, 1, 'right') :- D = HD, Y = HY, X > HX, pivoting((HX, HY, HD, HN), T, L, G, 1, 'right').
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G, 2, 'right') :- D = HD, Y = HY, X < HX, pivoting((HX, HY, HD, HN), T, L, G, 2, 'right').
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G, 1, 'left') :- D = HD, Y = HY, X < HX, pivoting((HX, HY, HD, HN), T, L, G, 1, 'left').
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G, 2, 'left') :- D = HD, Y = HY, X > HX, pivoting((HX, HY, HD, HN), T, L, G, 2, 'left').
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G, CurrentPlayer, View) :- D = HD, Y > HY, pivoting((HX, HY, HD, HN), T, L, G, CurrentPlayer, View).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G, 1, View) :- D < HD, pivoting((HX, HY, HD, HN), T, L, G, 1, View).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G, 2, View) :- D > HD, pivoting((HX, HY, HD, HN), T, L, G, 2, View).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], L, [(X, Y, D, N)|G], CurrentPlayer, View) :- pivoting((HX, HY, HD, HN), T, L, G, CurrentPlayer, View).

% quickSortGame(Game, View, Sorted Game)
/*  Quick sort algoritm to sort the Game,
    from high to low Depth,
    then from low to high height,
    then from low to high X.
*/
quickSortGame(List, CurrentPlayer, View, Sorted) :- quickSortGame(List, CurrentPlayer, View, [], Sorted).
quickSortGame([], _, _, Acc, Acc).
quickSortGame([H|T],CurrentPlayer,View,Acc,Sorted) :-
    pivoting(H, T, L1, L2, CurrentPlayer, View),
    quickSortGame(L1, CurrentPlayer, View, Acc, Sorted1),
    quickSortGame(L2, CurrentPlayer, View, [H|Sorted1], Sorted).

% Aux to overlap two "Blocks" based on their positions.
overlapBlocksAux((X1, Y1, D1, B1), (X2, Y2, D2, B2), Img) :-
    OffsetX is (((X1 - X2) * 13) + (6 * (D1 - D2))),
    OffsetY is (((Y1 - Y2) * 7) + (3 * (D1 - D2))),
    overlap(B1, B2, OffsetX, OffsetY, Img).

% overlapBlocks(Blcok1, Block2, Image overlaped blocks)
/*  Overlap two "Blocks" based on their positions,
    first block over the second,
    the blank space is field with ' ' (space characters).
*/
% Block = (X, Y, D, B)  | Y = Height, D = Depth, B = block image
overlapBlocks((X1, Y1, D1, B1), (X2, Y2, D2, B2), Img) :-
    length(B1, Length1),
    length(B2, Length2),
    Length1 < Length2,
    Diff is (Length2 - Length1),
    generate_list(Diff, '', Spaces),
    append(Spaces, B1, ImgSameSize),
    overlapBlocksAux((X1, Y1, D1, ImgSameSize), (X2, Y2, D2, B2), Img).

overlapBlocks((X1, Y1, D1, B1), (X2, Y2, D2, B2), Img) :-
    length(B1, Length1),
    length(B2, Length2),
    Length1 >= Length2,
    Diff is (Length1 - Length2),
    generate_list(Diff, '', Spaces),
    append(Spaces, B2, ImgSameSize),
    overlapBlocksAux((X1, Y1, D1, B1), (X2, Y2, D2, ImgSameSize), Img).

% computeGameImg(Sorted Game, Length, View, (_, _, _, Game Image))
% Compute the full image of the game state.
computeGameImg([(X1, Y1, D1, B1) | []], _, _, 1, 'right', (X1, Y1, D1, B1)).
computeGameImg([(X1, Y1, D1, B1) | Tail], _, _, 1, 'right', (XR, YR, DR, Img)) :-
    computeGameImg(Tail, _, _, 1, 'right', (X2, Y2, D2, B2)),
    min(X1, X2, XR),
    min(Y1, Y2, YR),
    min(D1, D2, DR),
    overlapBlocks((X1, Y1, D1, B1), (X2, Y2, D2, B2), Img).

computeGameImg([(X1, Y1, D1, B1) | []], Length, Depth, 2, 'right', (NewX, Y1, NewD, B1)) :- NewX is (Length - X1), NewD is (Depth - D1).
computeGameImg([(X1, Y1, D1, B1) | Tail], Length, Depth, 2, 'right', (XR, YR, DR, Img)) :-
    computeGameImg(Tail, Length, Depth, 2, 'right', (X2, Y2, D2, B2)),
    NewX is (Length - X1),
    min(NewX, X2, XR),
    min(Y1, Y2, YR),
    NewD is (Depth - D1),
    min(NewD, D2, DR),
    overlapBlocks((NewX, Y1, NewD, B1), (X2, Y2, D2, B2), Img).


computeGameImg([(X1, Y1, D1, B1) | []], Length, _, 1, 'left', (NewX, Y1, D1, B1)) :- NewX is (Length - X1).
computeGameImg([(X1, Y1, D1, B1) | Tail], Length, _, 1, 'left', (XR, YR, DR, Img)) :-
    computeGameImg(Tail, Length, _, 1, 'left', (X2, Y2, D2, B2)),
    NewX is (Length - X1),
    min(NewX, X2, XR),
    min(Y1, Y2, YR),
    min(D1, D2, DR),
    overlapBlocks((NewX, Y1, D1, B1), (X2, Y2, D2, B2), Img).

computeGameImg([(X1, Y1, D1, B1) | []], _, Depth, 2, 'left', (X1, Y1, NewD, B1)) :- NewD is (Depth - D1).
computeGameImg([(X1, Y1, D1, B1) | Tail], Length, Depth, 2, 'left', (XR, YR, DR, Img)) :-
    computeGameImg(Tail, Length, Depth, 2, 'left', (X2, Y2, D2, B2)),
    min(X1, X2, XR),
    min(Y1, Y2, YR),
    NewD is (Depth - D1),
    min(NewD, D2, DR),
    overlapBlocks((X1, Y1, NewD, B1), (X2, Y2, D2, B2), Img).

% getGameImg(Game, Length, Height, Depth, Game Image)
% Gets the full game state image.
% Game = [Turtle, Turtle, ...]
% Turtle = (X, Y, D, N, T)  | Y = Height, D = Depth, N = turtle number in character form Ex.: N = '2', T = team 1 (white) or 2 (black)
% Coordinates start at 1,1,1
getGameImg(Game, Length, Height, Depth, CurrentPlayer, View, Slice, GameImg) :-
    maplist(getBlock, Game, Blocks),
    completeGameBlocks(Blocks, Depth, Length, CompletedBlocks),
    quickSortGame(CompletedBlocks, CurrentPlayer, View, Sorted),   % view = 'right' or 'left'
    reverse(Sorted, R),
    computeGameImg(R, Length, Depth, CurrentPlayer, View, (_, _, _, TempGameImg1)),
    adjust_view(TempGameImg1, View, TempGameImg2),
    remove_empty_or_spaces(TempGameImg2, TempGameImg3),
    (
        (CurrentPlayer = 2, (Slice > 0, Slice =< Length)) -> (NewSlice is (Length - Slice + 1))
        ; NewSlice = Slice
    ),
    set_game_img_coords(TempGameImg3, Length, Depth, View, NewSlice, GameImg).

% adjust_view(GameImg, View, UpdatedGameImg)
% Adjusts the game image if view is left.
adjust_view(GameImg, 'right', GameImg).
adjust_view(GameImg, 'left', UpdatedGameImg) :-
    maplist(atom_length, GameImg, Lengths),
    maxlist(Lengths, MaxLength),  % Find the longest atom length
    maplist(reverse_pad_replace(MaxLength), GameImg, UpdatedGameImg).

% Reverse, pad, and replace '/' with '\' in a single atom
reverse_pad_replace(MaxLength, Atom, PaddedReversedAtom) :-
    atom_chars(Atom, Chars),
    maplist(replace_slash, Chars, ProcessedChars),  % Replace '/' with '\'
    reverse(ProcessedChars, ReversedChars),
    length(ReversedChars, CurrentLength),
    PaddingLength is MaxLength - CurrentLength,
    % Add spaces for padding
    length(Padding, PaddingLength),
    maplist(=(' '), Padding),  % Fill Padding with spaces
    append(Padding, ReversedChars, PaddedChars),
    atom_chars(PaddedReversedAtom, PaddedChars).

% Replace '/' with '\' or keep the character unchanged
replace_slash('/', '\\').
replace_slash(Char, Char) :- Char \= '/'.

% Remove the first empty lines
remove_empty_or_spaces([], []).
remove_empty_or_spaces([H|T], Result) :-
    is_empty_or_spaces(H),
    remove_empty_or_spaces(T, Result).

remove_empty_or_spaces(Result, Result).

% Helper predicate to check if an atom is empty or made of spaces
is_empty_or_spaces(Atom) :-
    atom_chars(Atom, Chars),
    all_spaces(Chars). % Check if all codes are spaces

% Check if a list of chars is empty or contains only spaces
all_spaces([]).
all_spaces(List) :- maplist(=(' '), List).

% set_game_img_coords(GameImg, Length, Depth, View, Slice, CoordsGameImg)
set_game_img_coords(GameImg, Length, _, 'right', 0, CoordsGameImg) :-
    get_bottom_coords_line(Length, Length, ' ', CoordsLine),
    append(GameImg, ['', CoordsLine, ''], CoordsGameImg).

set_game_img_coords(GameImg, Length, Depth, 'left', 0, CoordsGameImg) :-
    PaddingLength is (6 * Depth + 1),
    length(Padding, PaddingLength),
    maplist(=(' '), Padding),
    atom_chars(Start, Padding),
    get_bottom_coords_line(Length, Length, Start, CoordsLine),
    append(GameImg, ['', CoordsLine, ''], CoordsGameImg).

set_game_img_coords(GameImg, _, _, 'right', Slice, CoordsGameImg) :-
    PaddingLength is ((Slice - 1) * 13 + 1),
    length(Padding, PaddingLength),
    maplist(=(' '), Padding),
    atom_chars(Start, Padding),
    get_bottom_coords_line(1, Slice, Start, CoordsLine),
    append(GameImg, ['', CoordsLine, ''], CoordsGameImg).

set_game_img_coords(GameImg, _, Depth, 'left', Slice, CoordsGameImg) :-
    PaddingLength is ((6 * Depth) + ((Slice - 1) * 13 + 1)),
    length(Padding, PaddingLength),
    maplist(=(' '), Padding),
    atom_chars(Start, Padding),
    get_bottom_coords_line(1, Slice, Start, CoordsLine),
    append(GameImg, ['', CoordsLine, ''], CoordsGameImg).

% get_bottom_coords_line(GameImg, Index, Depth, Line)
get_bottom_coords_line(0, _, Start, Start).
get_bottom_coords_line(Count, Index, Start, Line) :-
    int_to_char(Index, Num),
    atom_chars(Num, NumChars),
    append([' ', ' ', ' ', ' ', ' '], NumChars, TempChars1),
    length(TempChars1, CurrentLength),
    PaddingLength is 13 - CurrentLength,
    length(Padding, PaddingLength),
    maplist(=(' '), Padding),
    append(TempChars1, Padding, FinalChars),
    atom_chars(Str, FinalChars),
    IndexDec is (Index - 1),
    CountDec is (Count - 1),
    get_bottom_coords_line(CountDec, IndexDec, Start, PartialLine),
    atom_concat(PartialLine, Str, Line).

% Define between/3
between(Low, High, Low) :-
    Low =< High.
between(Low, High, Value) :-
    Low < High,
    Next is Low + 1,
    between(Next, High, Value).

% Generate the list of coordinates of Y (height) = 0, X and D starting at 1
generate_coords(XMax, DMax, Coords) :-
    findall((X, 1, D),
            (between(1, XMax, X), between(1, DMax, D)),
            Coords).

% completeGameBlocks(Blocks, Depth, Length, Completed)
% Adds the ground blocks images to the Blocks list to draw.
% Blocks = [Block, Block, ...]
% Block = (X, Y, D, B)  | Y = Height, D = Depth, B = block image
% Coordinates start at 1,1,1
completeGameBlocks(Blocks, Depth, Length, Completed) :-
    generate_coords(Length, Depth, Coords),
    getGrounImg(Img),
    findall((X, Y, D, Img),
            (member((X, Y, D), Coords),
             \+ member((X, Y, D, _), Blocks)),
            Ground),
    append(Blocks, Ground, Completed).


% Converts a Turtle into a Block.
% Turtle = (X, Y, D, N, T)  | Y = Height, D = Depth, N = turtle number in character form Ex.: N = '2', T = team 1 (white) or 2 (black)
% Block = (X, Y, D, B)  | Y = Height, D = Depth, B = block image
getBlock((X, Y, D, N, 1), (X, Y, D, Block)) :- getWhiteCubeImg(N, Block).
getBlock((X, Y, D, N, 2), (X, Y, D, Block)) :- getBlackCubeImg(N, Block).

% getWhiteCubeImg(N, Image)
% Gets the block image of the Turte N.
getWhiteCubeImg(N, Img) :- getWhiteCubeImg(1, N, Img).
getWhiteCubeImg(1, N, ['       ____________'|Img]) :- getWhiteCubeImg(2, N, Img).
getWhiteCubeImg(2, N, ['     /            /|'|Img]) :- getWhiteCubeImg(3, N, Img).
getWhiteCubeImg(3, N, [Str|Img]) :- atom_concat('   /     ', N, Partial), atom_concat(Partial, '      /  |', Str), getWhiteCubeImg(4, N, Img).
getWhiteCubeImg(4, N, [' /___________ /    |'|Img]) :- getWhiteCubeImg(5, N, Img).
getWhiteCubeImg(5, N, ['|            |     |'|Img]) :- getWhiteCubeImg(6, N, Img).
getWhiteCubeImg(6, N, [Str|Img]) :- atom_concat('|            |  ', N, Partial), atom_concat(Partial, '  |', Str), getWhiteCubeImg(7, N, Img).
getWhiteCubeImg(7, N, ['|            |     |'|Img]) :- getWhiteCubeImg(8, N, Img).
getWhiteCubeImg(8, N, [Str|Img]) :- atom_concat('|     ', N, Partial), atom_concat(Partial, '      |     |', Str), getWhiteCubeImg(9, N, Img).
getWhiteCubeImg(9, N, ['|            |    /'|Img]) :- getWhiteCubeImg(10, N, Img).
getWhiteCubeImg(10, N, ['|            |  /'|Img]) :- getWhiteCubeImg(11, N, Img).
getWhiteCubeImg(11, _, ['|____________|/']).

% getBlackCubeImg(N, Image)
% Gets the block image of the Turte N.
getBlackCubeImg(N, Img) :- getBlackCubeImg(1, N, Img).
getBlackCubeImg(1, N, ['       ____________'|Img]) :- getBlackCubeImg(2, N, Img).
getBlackCubeImg(2, N, ['     /            /|'|Img]) :- getBlackCubeImg(3, N, Img).
getBlackCubeImg(3, N, [Str|Img]) :- atom_concat('   / * * ', N, Partial), atom_concat(Partial, ' * *  /**|', Str), getBlackCubeImg(4, N, Img).
getBlackCubeImg(4, N, [' /___________ /** *|'|Img]) :- getBlackCubeImg(5, N, Img).
getBlackCubeImg(5, N, ['|            |*   *|'|Img]) :- getBlackCubeImg(6, N, Img).
getBlackCubeImg(6, N, [Str|Img]) :- atom_concat('| *********  |* ', N, Partial), atom_concat(Partial, ' *|', Str), getBlackCubeImg(7, N, Img).
getBlackCubeImg(7, N, ['| *       *  |*   *|'|Img]) :- getBlackCubeImg(8, N, Img).
getBlackCubeImg(8, N, [Str|Img]) :- atom_concat('| *   ', N, Partial), atom_concat(Partial, '   *  |*   *|', Str), getBlackCubeImg(9, N, Img).
getBlackCubeImg(9, N, ['| *       *  |* **/'|Img]) :- getBlackCubeImg(10, N, Img).
getBlackCubeImg(10, N, ['| *********  |**/'|Img]) :- getBlackCubeImg(11, N, Img).
getBlackCubeImg(11, _, ['|____________|/']).

% getGrounImg(Image)
% Gets the ground image.
getGrounImg(Img) :- getGrounImg(1, Img).
getGrounImg(1, ['       ____________'|Img]) :- getGrounImg(2, Img).
getGrounImg(2, ['     /            /'|Img]) :- getGrounImg(3, Img).
getGrounImg(3, ['   /            /'|Img]) :- getGrounImg(4, Img).
getGrounImg(4, [' /___________ /']).

% getMainMenuImg(Image)
% Gets the main menu image.
getMainMenuImg(Img) :- getMainMenuImg(1, Img).
getMainMenuImg(1, ['      ___           ___           ___           ___           ___       ___           ___     '|Img]) :- getMainMenuImg(2, Img).
getMainMenuImg(2, ['     /\\  \\         /\\__\\         /\\  \\         /\\  \\         /\\__\\     /\\  \\         /\\  \\    '|Img]) :- getMainMenuImg(3, Img).
getMainMenuImg(3, ['     \\:\\  \\       /:/  /        /::\\  \\        \\:\\  \\       /:/  /    /::\\  \\       /::\\  \\   '|Img]) :- getMainMenuImg(4, Img).
getMainMenuImg(4, ['      \\:\\  \\     /:/  /        /:/\\:\\  \\        \\:\\  \\     /:/  /    /:/\\:\\  \\     /:/\\ \\  \\  '|Img]) :- getMainMenuImg(5, Img).
getMainMenuImg(5, ['      /::\\  \\   /:/  /  ___   /::\\~\\:\\  \\       /::\\  \\   /:/  /    /::\\~\\:\\  \\   _\\:\\~\\ \\  \\ '|Img]) :- getMainMenuImg(6, Img).
getMainMenuImg(6, ['     /:/\\:\\__\\ /:/__/  /\\__\\ /:/\\:\\ \\:\\__\\     /:/\\:\\__\\ /:/__/    /:/\\:\\ \\:\\__\\ /\\ \\:\\ \\ \\__\\'|Img]) :- getMainMenuImg(7, Img).
getMainMenuImg(7, ['    /:/  \\/__/ \\:\\  \\ /:/  / \\/_|::\\/:/  /    /:/  \\/__/ \\:\\  \\    \\:\\~\\:\\ \\/__/ \\:\\ \\:\\ \\/__/'|Img]) :- getMainMenuImg(8, Img).
getMainMenuImg(8, ['   /:/  /       \\:\\  /:/  /     |:|::/  /    /:/  /       \\:\\  \\    \\:\\ \\:\\__\\    \\:\\ \\:\\__\\  '|Img]) :- getMainMenuImg(9, Img).
getMainMenuImg(9, ['   \\/__/         \\:\\/:/  /      |:|\\/__/     \\/__/         \\:\\  \\    \\:\\ \\/__/     \\:\\/:/  /  '|Img]) :- getMainMenuImg(10, Img).
getMainMenuImg(10, ['                  \\::/  /       |:|  |                      \\:\\__\\    \\:\\__\\        \\::/  /   '|Img]) :- getMainMenuImg(11, Img).
getMainMenuImg(11, ['                   \\/__/         \\|__|                       \\/__/     \\/__/         \\/__/   '|Img]) :- getMainMenuImg(12, Img).
getMainMenuImg(12, [''|Img]) :- getMainMenuImg(13, Img).
getMainMenuImg(13, [''|Img]) :- getMainMenuImg(14, Img).
getMainMenuImg(14, ['                                     _,.---.---.---.--.._ '|Img]) :- getMainMenuImg(15, Img).
getMainMenuImg(15, ['                                 _.-\' `--.`---.`---\'-. _,`--.._'|Img]) :- getMainMenuImg(16, Img).
getMainMenuImg(16, ['                                /`--._ .\'.     `.     `,`-.`-._\\'|Img]) :- getMainMenuImg(17, Img).
getMainMenuImg(17, ['                               ||   \\  `.`---.__`__..-`. ,\'`-._/'|Img]) :- getMainMenuImg(18, Img).
getMainMenuImg(18, ['                          _  ,`\\ `-._\\   \\    `.    `_.-`-._,``-.'|Img]) :- getMainMenuImg(19, Img).
getMainMenuImg(19, ['                       ,`   `-_ \\/ `-.`--.\\    _\\_.-\'\\__.-`-.`-._`.'|Img]) :- getMainMenuImg(20, Img).
getMainMenuImg(20, ['                      (_.o> ,--. `._/\'--.-`,--`  \\_.-\'       \\`-._ \\'|Img]) :- getMainMenuImg(21, Img).
getMainMenuImg(21, ['                       `---\'    `._ `---._/__,----`           `-. `-\\'|Img]) :- getMainMenuImg(22, Img).
getMainMenuImg(22, ['                                 /_, ,  _..-\'                    `-._\\'|Img]) :- getMainMenuImg(23, Img).
getMainMenuImg(23, ['                                 \\_, \\/ ._('|Img]) :- getMainMenuImg(24, Img).
getMainMenuImg(24, ['                                  \\_, \\/ ._\\'|Img]) :- getMainMenuImg(25, Img).
getMainMenuImg(25, ['                                   `._,\\/ ._\\'|Img]) :- getMainMenuImg(26, Img).
getMainMenuImg(26, ['                                     `._// ./`-._'|Img]) :- getMainMenuImg(27, Img).
getMainMenuImg(27, ['                                       `-._-_-_.-\''|Img]) :- getMainMenuImg(28, Img).
getMainMenuImg(28, [''|Img]) :- getMainMenuImg(29, Img).
getMainMenuImg(29, [''|Img]) :- getMainMenuImg(30, Img).
getMainMenuImg(30, ['                                      (P)lay'|Img]) :- getMainMenuImg(31, Img).
getMainMenuImg(31, ['                                      (Q)uit'|Img]) :- getMainMenuImg(32, Img).
getMainMenuImg(32, [''|Img]) :- getMainMenuImg(33, Img).
getMainMenuImg(33, ['']).

% getPlayerMenuImg(Player, Img)
% Gets the player menu image with the player number on it.
getPlayerMenuImg(Player, Img) :- getPlayerMenuImg(1, Player, Img).
getPlayerMenuImg(1, Player, ['                           ________________'|Img]) :- getPlayerMenuImg(2, Player, Img).
getPlayerMenuImg(2, Player, ['                       _,-\'\'######:@@@@@@@@`-._'|Img]) :- getPlayerMenuImg(3, Player, Img).
getPlayerMenuImg(3, Player, ['                   _,-\'## `.##### ;@@@@@@@,#`. `-._'|Img]) :- getPlayerMenuImg(4, Player, Img).
getPlayerMenuImg(4, Player, ['                __/#####,\'  `------------\'\\###\\_   `._'|Img]) :- getPlayerMenuImg(5, Player, Img).
getPlayerMenuImg(5, Player, [Str|Img]) :- atom_concat('     ____      /___ `-\'~  _/   Player  ', Player, Partial), atom_concat(Partial, '   \\####\\  _\'#`.', Str), getPlayerMenuImg(6, Player, Img).
getPlayerMenuImg(6, _, [' ,--\'___ `---._____\\\' `;,/                  `####`;####;'|Img]) :- getPlayerMenuImg(7, _, Img).
getPlayerMenuImg(7, _, ['|.<~(0)~   `  .  ,  )  ;`       (H)uman       `:~  \\###`.'|Img]) :- getPlayerMenuImg(8, _, Img).
getPlayerMenuImg(8, _, ['|  \\ ~~  ;    ; ;  / /.\'       (C)omputer       \\   ~\\,\'\\`.'|Img]) :- getPlayerMenuImg(9, _, Img).
getPlayerMenuImg(9, _, ['`-----\'   ,  _     |:::.                        |___,\' \\\\\\ ;'|Img]) :- getPlayerMenuImg(10, _, Img).
getPlayerMenuImg(10, _, ['  `-----.___,---.__\\_:::`-----         ------\'::| ::::\\_\\\\/'|Img]) :- getPlayerMenuImg(11, _, Img).
getPlayerMenuImg(11, _, ['         /     `-.___\\__:    | ::::::::|   :::___\\,---\' )~'|Img]) :- getPlayerMenuImg(12, _, Img).
getPlayerMenuImg(12, _, ['        ( )  "  (     / `------\'~~~~~~`------\' )  )     ;'|Img]) :- getPlayerMenuImg(13, _, Img).
getPlayerMenuImg(13, _, ['         ; (  " )    (       /            \\ "  \\  \\_-    \\_'|Img]) :- getPlayerMenuImg(14, _, Img).
getPlayerMenuImg(14, _, ['         `,) .   ;   : )  ; ;              ;    ;   \\  -\'  \\'|Img]) :- getPlayerMenuImg(15, _, Img).
getPlayerMenuImg(15, _, ['        {=      ,\'   `, (   \\             ,\'\'\' /     ;  -  ;|'|Img]) :- getPlayerMenuImg(16, _, Img).
getPlayerMenuImg(16, _, ['         ~~~~~~~\'    _`.  "  ;   ~~~~~~~  `vvv-\'     \\/\\/\\/`\''|Img]) :- getPlayerMenuImg(17, _, Img).
getPlayerMenuImg(17, _, ['                    {= _____;'|Img]) :- getPlayerMenuImg(18, _, Img).
getPlayerMenuImg(18, _, ['                     ~~~~~~~                        ~~~~~~~~'|Img]) :- getPlayerMenuImg(19, _, Img).
getPlayerMenuImg(19, _, [''|Img]) :- getPlayerMenuImg(20, _, Img).
getPlayerMenuImg(20, _, ['']).

% getPlayerMenuImg(Player, Img)
% Gets the player menu image with the player number on it.
getBoardMenuImg(Player1, Player2, Size, Img) :- getBoardMenuImg(1, Player1, Player2, Size, Img).
getBoardMenuImg(1, Player1, Player2, Size, [''|Img]) :- getBoardMenuImg(2, Player1, Player2, Size, Img).
getBoardMenuImg(2, Player1, Player2, Size, ['~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~'|Img]) :- getBoardMenuImg(3, Player1, Player2, Size, Img).
getBoardMenuImg(3, Player1, Player2, Size, ['        .         PLAYER  1                PLAYER  2         .  __      '|Img]) :- getBoardMenuImg(4, Player1, Player2, Size, Img).
getBoardMenuImg(4, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(1, Player1, Player2, '             ', '      ', '      /o \\/    ', Str), getBoardMenuImg(5, Player1, Player2, Size, Img).
getBoardMenuImg(5, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(2, Player1, Player2, '         .   ', '      ', '      \\__/\\    ', Str), getBoardMenuImg(6, Player1, Player2, Size, Img).
getBoardMenuImg(6, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(3, Player1, Player2, '     \\   .   ', '      ', '               ', Str), getBoardMenuImg(7, Player1, Player2, Size, Img).
getBoardMenuImg(7, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(4, Player1, Player2, '     /\\ .    ', '      ', '               ', Str), getBoardMenuImg(8, Player1, Player2, Size, Img).
getBoardMenuImg(8, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(5, Player1, Player2, '   >=)\'>     ', '      ', '               ', Str), getBoardMenuImg(9, Player1, Player2, Size, Img).
getBoardMenuImg(9, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(6, Player1, Player2, '     \\/      ', '  VS  ', '   .           ', Str), getBoardMenuImg(10, Player1, Player2, Size, Img).
getBoardMenuImg(10, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(7, Player1, Player2, '     /       ', '      ', '    .   __     ', Str), getBoardMenuImg(11, Player1, Player2, Size, Img).
getBoardMenuImg(11, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(8, Player1, Player2, '             ', '      ', '       <\'_><   ', Str), getBoardMenuImg(12, Player1, Player2, Size, Img).
getBoardMenuImg(12, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(9, Player1, Player2, '             ', '      ', '        `      ', Str), getBoardMenuImg(13, Player1, Player2, Size, Img).
getBoardMenuImg(13, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(10, Player1, Player2, '    (        ', '      ', '               ', Str), getBoardMenuImg(14, Player1, Player2, Size, Img).
getBoardMenuImg(14, Player1, Player2, Size, [Str|Img]) :- getBoardMenuPlayerLine(11, Player1, Player2, '     )  /,   ', '      ', '   (           ', Str), getBoardMenuImg(15, Player1, Player2, Size, Img).
getBoardMenuImg(15, Player1, Player2, Size, ['    (  <\')=<   (    ,/.                                      )          '|Img]) :- getBoardMenuImg(16, Player1, Player2, Size, Img).
getBoardMenuImg(16, Player1, Player2, Size, ['     )     (    ) <\')  `=<   (S)tart Game              )    (           '|Img]) :- getBoardMenuImg(17, Player1, Player2, Size, Img).
getBoardMenuImg(17, Player1, Player2, Size, [Str|Img]) :- getBoardSizeStr(Size, SizeStr), atom_concat('    (       )  (   ``\\``  (B)oard Size: ', SizeStr, Str1), atom_concat(Str1, '       (      )          ', Str), getBoardMenuImg(18, Player1, Player2, Size, Img).
getBoardMenuImg(18, Player1, Player2, Size, ['_____)_____(____)______________________________________)____(___________'|Img]) :- getBoardMenuImg(19, Player1, Player2, Size, Img).
getBoardMenuImg(19, Player1, Player2, Size, [''|Img]) :- getBoardMenuImg(20, Player1, Player2, Size, Img).
getBoardMenuImg(20, _, _, _, ['']).

% getBoardMenuPlayerLine(N, Player1, Player2, StartStr, MiddleStr, EndStr, Line)
% Gets the N line of the Players characters in the Board Menu Image.
getBoardMenuPlayerLine(N, Player1, Player2, StartStr, MiddleStr, EndStr, Line) :-
    getPlayerLine(N, Player1, Str1),
    getPlayerLine(N, Player2, Str2),
    atom_concat(StartStr, Str1, Partial1),
    atom_concat(Partial1, MiddleStr, Partial2),
    atom_concat(Partial2, Str2, Partial3),
    atom_concat(Partial3, EndStr, Line).

% getBoardSizeStr(Length-Depth, Str)
% Formats the length (L) and depth (D) numbers to 'L - D  ', that has always 7 lenght
getBoardSizeStr(Length-Depth, Str) :-
    number_chars(Length, LengthChars),  % Convert Length to list of characters
    number_chars(Depth, DepthChars),    % Convert Depth to list of characters
    append(LengthChars, [' ', '-', ' '], TempChars1), % Create intermediate list
    append(TempChars1, DepthChars, TempChars2),      % Append Depth characters
    length(TempChars2, CurrentLength),
    PaddingLength is 7 - CurrentLength,  % Calculate remaining padding
    length(Padding, PaddingLength),      % Create a list of spaces for padding
    maplist(=(' '), Padding),            % Fill the padding with spaces
    append(TempChars2, Padding, FinalChars), % Append padding to the atom
    atom_chars(Str, FinalChars).        % Convert character list to atom


% getPlayerLine(Line number, Player, Line)
% Gets the player's image's line.
getPlayerLine(1, 1, '                   ').
getPlayerLine(2, 1, '          |\\       ').
getPlayerLine(3, 1, '           \\\\      ').
getPlayerLine(4, 1, '      .-"""-||     ').
getPlayerLine(5, 1, '     / _\\__ ||     ').
getPlayerLine(6, 1, '     |/____`||     ').
getPlayerLine(7, 1, '     ((__,__)|     ').
getPlayerLine(8, 1, '      |  __.\'/     ').
getPlayerLine(9, 1, '      \'.(_).\'      ').
getPlayerLine(10, 1, '                   ').
getPlayerLine(11, 1, '                   ').

getPlayerLine(1, 3, '   _____________   ').
getPlayerLine(2, 3, '  |  _________  |  ').
getPlayerLine(3, 3, '  | |         | |  ').
getPlayerLine(4, 3, '  | |  O   O  | |  ').
getPlayerLine(5, 3, '  | |  \\___/  | |  ').
getPlayerLine(6, 3, '  | |__     __| |  ').
getPlayerLine(7, 3, '  |____|\\_/|____|  ').
getPlayerLine(8, 3, '    ___|/ \\|___    ').
getPlayerLine(9, 3, '   / ********* \\   ').
getPlayerLine(10, 3, ' /  ***********  \\ ').
getPlayerLine(11, 3, '-------------------').

getPlayerLine(1, 4, '   _____________   ').
getPlayerLine(2, 4, '  |  _________  |  ').
getPlayerLine(3, 4, '  | |         | |  ').
getPlayerLine(4, 4, '  | |  o   o  | |  ').
getPlayerLine(5, 4, '  | |   ___   | |  ').
getPlayerLine(6, 4, '  | |__     __| |  ').
getPlayerLine(7, 4, '  |____|\\_/|____|  ').
getPlayerLine(8, 4, '    ___|/ \\|___    ').
getPlayerLine(9, 4, '   / ********* \\   ').
getPlayerLine(10, 4, ' /  ***********  \\ ').
getPlayerLine(11, 4, '-------------------').

getPlayerLine(1, 5, '   _____________   ').
getPlayerLine(2, 5, '  |  _________  |  ').
getPlayerLine(3, 5, '  | |         | |  ').
getPlayerLine(4, 5, '  | |  \\   /  | |  ').
getPlayerLine(5, 5, '  | |   ___   | |  ').
getPlayerLine(6, 5, '  | |__     __| |  ').
getPlayerLine(7, 5, '  |____|\\_/|____|  ').
getPlayerLine(8, 5, '    ___|/ \\|___    ').
getPlayerLine(9, 5, '   / ********* \\   ').
getPlayerLine(10, 5, ' /  ***********  \\ ').
getPlayerLine(11, 5, '-------------------').

/*
                           ________________
                       _,-''######:@@@@@@@@`-._
                   _,-'## `.##### ;@@@@@@@,#`. `-._
                __/#####,'  `------------'\###\_   `._
     ____      /___ `-'~  _/!!!!!/###;!!!!!\####\  _'#`.
 ,--'___ `---._____\' `;,/!!!!!/#####\ !!!!!`####`;####;
|.<~(0)~   `  .  ,  )  ;`-----'-------`-------`:~  \###`.
|  \ ~~  ;    ; ;  / /.'llll |@@@@@@@@@| #######\   ~\,'\`.
`-----'   ,  _     |:::.llll |@@@@@@@@@| #######|___,' \\\ ;
  `-----.___,---.__\_:::`-----'       `------'::| ::::\_\\/
         /     `-.___\__:    | ::::::::|   :::___\,---' )~
        ( )  "  (     / `------'~~~~~~`------' )  )     ;
         ; (  " )    (       /            \ "  \  \_-    \_
         `,) .   ;   : )  ; ;              ;    ;   \  -'  \
        {=      ,'   `, (   \             ,''' /     ;  -  ;|
         ~~~~~~~'    _`.  "  ;   ~~~~~~~  `vvv-'     \/\/\/`'
                    {= _____;
                     ~~~~~~~                        ~~~~~~~~
*/
/*
                           ________________
                       _,-''######:@@@@@@@@`-._
                   _,-'## `.##### ;@@@@@@@,#`. `-._
                __/#####,'  `------------'\###\_   `._
     ____      /___ `-'~  _/               \####\  _'#`.
 ,--'___ `---._____\' `;,/                  `####`;####;
|.<~(0)~   `  .  ,  )  ;`                     `:~  \###`.
|  \ ~~  ;    ; ;  / /.'                        \   ~\,'\`.
`-----'   ,  _     |:::.                        |___,' \\\ ;
  `-----.___,---.__\_:::`-----         ------'::| ::::\_\\/
         /     `-.___\__:    | ::::::::|   :::___\,---' )~
        ( )  "  (     / `------'~~~~~~`------' )  )     ;
         ; (  " )    (       /            \ "  \  \_-    \_
         `,) .   ;   : )  ; ;              ;    ;   \  -'  \
        {=      ,'   `, (   \             ,''' /     ;  -  ;|
         ~~~~~~~'    _`.  "  ;   ~~~~~~~  `vvv-'     \/\/\/`'
                    {= _____;
                     ~~~~~~~                        ~~~~~~~~
*/
/*
                           ________________
                       _,-''######:@@@@@@@@`-._
                   _,-'## `.##### ;@@@@@@@,#`. `-._
                __/#####,'  `------------'\###\_   `._
     ____      /___ `-'~  _/   Player  N   \####\  _'#`.
 ,--'___ `---._____\' `;,/                  `####`;####;
|.<~(0)~   `  .  ,  )  ;`       (H)uman       `:~  \###`.
|  \ ~~  ;    ; ;  / /.'       (C)omputer       \   ~\,'\`.
`-----'   ,  _     |:::.                        |___,' \\\ ;
  `-----.___,---.__\_:::`-----         ------'::| ::::\_\\/
         /     `-.___\__:    | ::::::::|   :::___\,---' )~
        ( )  "  (     / `------'~~~~~~`------' )  )     ;
         ; (  " )    (       /            \ "  \  \_-    \_
         `,) .   ;   : )  ; ;              ;    ;   \  -'  \
        {=      ,'   `, (   \             ,''' /     ;  -  ;|
         ~~~~~~~'    _`.  "  ;   ~~~~~~~  `vvv-'     \/\/\/`'
                    {= _____;
                     ~~~~~~~                        ~~~~~~~~
*/
/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
         .               `         /
                          .    ,../...       .
          .                .  /       `\  /  .
     \    .        o         < '  )     =<
     /\  .                    \ \      /  \   .  __
   >=)'>                       `'\'"'"'         /o \/
     \/ .    /         o              /,        \__/\    .:/
     /   .  /--\ /         /         <')=<     .      ,,///;,   ,;/
                                                     ::::::::;;\\\
             \            \_/            .            ''\\\\\'' ';\
    (                      \              .   __
     )                                       <'_><          (
    (          (                ,/..          `              )
     )     (    )             <')   `=<                )    (
    (       )  (               ``\```                 (      )
_____)_____(____)______________________________________)____(___________
*/
/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        .         PLAYER  1                PLAYER  2         .  __      
            *********************    *********************     /o \/    
         .  *********************    *********************     \__/\    
     \   .  *********************    *********************              
     /\ .   *********************    *********************              
   >=)'>    *********************    *********************              
     \/     ********************* VS *********************  .           
     /      *********************    *********************   .   __     
            *********************    *********************      <'_><   
            *********************    *********************       `      
    (       *********************    *********************              
     )  /,  *********************    *********************  (           
    (  <')=<   (    ,/.                                      )          
     )     (    ) <')  `=<   (S)tart Game              )    (           
    (       )  (   ``\``  (B)oard Size: 2 - 4         (      )          
_____)_____(____)______________________________________)____(___________
*/
/*
(S)tart Game
(B)oard Size: 2 - 4
Set board lenght (current = 2): 
Set board depth (current = 4): 
*/
/*

            |\
             \\
        .-"""-||
       / _\__ ||
       |/____`||
       ((__,__)|
        |  __.'/
        '.(_).'


*/
/*
   _____________   
  |  _________  |  
  | |         | |  
  | |  O   O  | |  
  | |  \___/  | |  
  | |__     __| |  
  |____|\_/|____|  
    ___|/ \|___    
   / ********* \   
 /  ***********  \ 
-------------------
*/
/*
   _____________ 
  |  _________  |
  | |         | |
  | |  o   o  | |
  | |   ___   | |
  | |__     __| |
  |____|\_/|____|
    ___|/ \|___
   / ********* \  
 /  ***********  \
-------------------
*/

/*
   _____________ 
  |  _________  |
  | |         | |
  | |  \   /  | |
  | |   ___   | |
  | |__     __| |
  |____|\_/|____|
    ___|/ \|___
   / ********* \  
 /  ***********  \
-------------------
*/


/*
                                     )
                            )      ((     (
                           (        ))     )
                    )       )      //     (
               _   (        __    (     ~->>
        ,-----' |__,_~~___<'__`)-~__--__-~->> <
        | //  : | -__   ~__ o)____)),__ - '> >-  >
        | //  : |- \_ \ -\_\ -\ \ \ ~\_  \ ->> - ,  >>
        | //  : |_~_\ -\__\ \~'\ \ \, \__ . -<-  >>
        `-----._| `  -__`-- - ~~ -- ` --~> >
         _/___\_    //)_`//  | ||]
   _____[_______]_[~~-_ (.L_/  ||
  [____________________]' `\_,/'/
    ||| /          |||  ,___,'./
    ||| \          |||,'______|
    ||| /          /|| I==||
    ||| \       __/_||  __||__
-----||-/------`-._/||-o--o---o---
  ~~~~~'
*/