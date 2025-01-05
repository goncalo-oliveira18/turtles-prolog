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
drawGameState(1, PlayerOneAvailablePieces, _, PlayerOneScore, PlayerTwoScore) :-
    write('Player\'s 1 turn to play!'), nl,
    nl,
    write('Your score: '), write(PlayerOneScore), write('/3'), nl,
    write('Player\'s 2 score: '), write(PlayerTwoScore), write('/3'), nl,
    nl,
    drawUnhatchedTurtles(PlayerOneAvailablePieces), nl,
    nl.

drawGameState(2, _, PlayerTwoAvailablePieces, PlayerOneScore, PlayerTwoScore) :-
    write('Player\'s 2 turn to play!'), nl,
    nl,
    write('Your score: '), write(PlayerTwoScore), write('/3'), nl,
    write('Player\'s 1 score: '), write(PlayerOneScore), write('/3'), nl,
    nl,
    drawUnhatchedTurtles(PlayerTwoAvailablePieces), nl,
    nl.

% drawUnhatchedTurtles(Turtles)
% Writes the unhatched turtles to the console
drawUnhatchedTurtles([]) :- write('All turtles are hatched.').
drawUnhatchedTurtles(Turtles) :- write('Your unhatched turtles: '), drawUnhatchedTurtles(Turtles, _).
drawUnhatchedTurtles([H|[]], _) :- write(H).
drawUnhatchedTurtles([H|T], _) :-
    write(H), write(', '),
    drawUnhatchedTurtles(T, _).

% Displays in writing the move the given move
display_AI_move(Move, GameState) :-
    Move = ((X1, _, D1, Block, _)-(_, _, _, _, _),_),
    GameState = (_, _, Length, _, _, _, _, _, _, _, _, _, WaitAI, _),
    write('I will '),
    get_move_Str(Move, Length, MoveStr),
    write(MoveStr),
    if_then((\+((X1 = 0, D1 = 0))), (write(' turtle '), write(Block))),
    nl,
    if_then(WaitAI, (nl, write('Press ENTER to continue: '), skip_line, !)).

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
    if_then_else((CurrentPlayer = 2, (Slice > 0, Slice =< Length)), (NewSlice is (Length - Slice + 1)), NewSlice = Slice),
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
getWhiteCubeImg(3, N, [Str|Img]) :- padString(N, 2, PaddedN), atom_concat('   /     ', PaddedN, Partial), atom_concat(Partial, '     /  |', Str), getWhiteCubeImg(4, N, Img).
getWhiteCubeImg(4, N, [' /___________ /    |'|Img]) :- getWhiteCubeImg(5, N, Img).
getWhiteCubeImg(5, N, ['|            |     |'|Img]) :- getWhiteCubeImg(6, N, Img).
getWhiteCubeImg(6, N, [Str|Img]) :- padString(N, 2, PaddedN), atom_concat('|            |  ', PaddedN, Partial), atom_concat(Partial, ' |', Str), getWhiteCubeImg(7, N, Img).
getWhiteCubeImg(7, N, ['|            |     |'|Img]) :- getWhiteCubeImg(8, N, Img).
getWhiteCubeImg(8, N, [Str|Img]) :- padString(N, 2, PaddedN), atom_concat('|     ', PaddedN, Partial), atom_concat(Partial, '     |     |', Str), getWhiteCubeImg(9, N, Img).
getWhiteCubeImg(9, N, ['|            |    /'|Img]) :- getWhiteCubeImg(10, N, Img).
getWhiteCubeImg(10, N, ['|            |  /'|Img]) :- getWhiteCubeImg(11, N, Img).
getWhiteCubeImg(11, _, ['|____________|/']).

% getBlackCubeImg(N, Image)
% Gets the block image of the Turte N.
getBlackCubeImg(N, Img) :- getBlackCubeImg(1, N, Img).
getBlackCubeImg(1, N, ['       ____________'|Img]) :- getBlackCubeImg(2, N, Img).
getBlackCubeImg(2, N, ['     /            /|'|Img]) :- getBlackCubeImg(3, N, Img).
getBlackCubeImg(3, N, [Str|Img]) :- padString(N, 2, PaddedN), atom_concat('   / * * ', PaddedN, Partial), atom_concat(Partial, '* *  /**|', Str), getBlackCubeImg(4, N, Img).
getBlackCubeImg(4, N, [' /___________ /** *|'|Img]) :- getBlackCubeImg(5, N, Img).
getBlackCubeImg(5, N, ['|            |*   *|'|Img]) :- getBlackCubeImg(6, N, Img).
getBlackCubeImg(6, N, [Str|Img]) :- padString(N, 2, PaddedN), atom_concat('| *********  |* ', PaddedN, Partial), atom_concat(Partial, '*|', Str), getBlackCubeImg(7, N, Img).
getBlackCubeImg(7, N, ['| *       *  |*   *|'|Img]) :- getBlackCubeImg(8, N, Img).
getBlackCubeImg(8, N, [Str|Img]) :- padString(N, 2, PaddedN), atom_concat('| *   ', PaddedN, Partial), atom_concat(Partial, '  *  |*   *|', Str), getBlackCubeImg(9, N, Img).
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
getMainMenuImg(31, ['                                      (H)elp'|Img]) :- getMainMenuImg(32, Img).
getMainMenuImg(32, ['                                      (Q)uit'|Img]) :- getMainMenuImg(33, Img).
getMainMenuImg(33, [''|Img]) :- getMainMenuImg(34, Img).
getMainMenuImg(34, ['']).

% getMainMenuImg(Image)
% Gets the main menu image.
getRulesImg(Img) :- getRulesImg(1, Img).
getRulesImg(1, [''|Img]) :- getRulesImg(2, Img).
getRulesImg(2, ['PLAYTIME: 15 MINUTES'|Img]) :- getRulesImg(3, Img).
getRulesImg(3, ['PLAYERS: 2'|Img]) :- getRulesImg(4, Img).
getRulesImg(4, [''|Img]) :- getRulesImg(5, Img).
getRulesImg(5, ['--------------------------------------------------------------------------'|Img]) :- getRulesImg(6, Img).
getRulesImg(6, [''|Img]) :- getRulesImg(7, Img).
getRulesImg(7, ['DEFINITIONS:'|Img]) :- getRulesImg(8, Img).
getRulesImg(8, ['- Each player has N turtles (by default 5) of their color, WHITE or BLACK'|Img]) :- getRulesImg(9, Img).
getRulesImg(9, ['- Each turtle bears a single number representing three attributes at once:'|Img]) :- getRulesImg(10, Img).
getRulesImg(10, ['  - STRENGTH'|Img]) :- getRulesImg(11, Img).
getRulesImg(11, ['  - SIZE'|Img]) :- getRulesImg(12, Img).
getRulesImg(12, ['  - WEIGHT'|Img]) :- getRulesImg(13, Img).
getRulesImg(13, ['- The goal of the game is to be the first player to get three of their'|Img]) :- getRulesImg(14, Img).
getRulesImg(14, ['turtles past their opponent\'s end of the board.'|Img]) :- getRulesImg(15, Img).
getRulesImg(15, [''|Img]) :- getRulesImg(16, Img).
getRulesImg(16, ['--------------------------------------------------------------------------'|Img]) :- getRulesImg(17, Img).
getRulesImg(17, [''|Img]) :- getRulesImg(18, Img).
getRulesImg(18, ['GAMEPLAY:'|Img]) :- getRulesImg(19, Img).
getRulesImg(19, ['- Turtles on the board interact by PUSHING and STACKING on top of each'|Img]) :- getRulesImg(20, Img).
getRulesImg(20, ['other, depending on their attributes (numbers). You\'ll have to use these'|Img]) :- getRulesImg(21, Img).
getRulesImg(21, ['behaviors to your advantage to win.'|Img]) :- getRulesImg(22, Img).
getRulesImg(22, ['- Starting with White, players alternate taking turns moving one turtle'|Img]) :- getRulesImg(23, Img).
getRulesImg(23, ['per turn.'|Img]) :- getRulesImg(24, Img).
getRulesImg(24, [''|Img]) :- getRulesImg(25, Img).
getRulesImg(25, ['MOVING:'|Img]) :- getRulesImg(26, Img).
getRulesImg(26, ['Each turn, move one turtle in one of three ways:'|Img]) :- getRulesImg(27, Img).
getRulesImg(27, ['1. FORWARD MOVEMENT:'|Img]) :- getRulesImg(28, Img).
getRulesImg(28, ['   - Move a turtle from your nest onto the board (HATCHING). It must move'|Img]) :- getRulesImg(29, Img).
getRulesImg(29, ['   to one of the first spaces closest to you.'|Img]) :- getRulesImg(30, Img).
getRulesImg(30, ['2. BOARD MOVEMENT:'|Img]) :- getRulesImg(31, Img).
getRulesImg(31, ['   - Move one of your turtles already on the board to an adjacent,'|Img]) :- getRulesImg(32, Img).
getRulesImg(32, ['   non-diagonal space on the board.'|Img]) :- getRulesImg(33, Img).
getRulesImg(33, ['3. SCORING MOVES:'|Img]) :- getRulesImg(34, Img).
getRulesImg(34, ['   - Move one of your turtles on the far end of the board off the board'|Img]) :- getRulesImg(35, Img).
getRulesImg(35, ['   (gain one point).'|Img]) :- getRulesImg(36, Img).
getRulesImg(36, [''|Img]) :- getRulesImg(37, Img).
getRulesImg(37, ['MOVEMENT REQUIREMENTS:'|Img]) :- getRulesImg(38, Img).
getRulesImg(38, ['- If moving into an occupied space, the turtle must either CLIMB (stack on'|Img]) :- getRulesImg(39, Img).
getRulesImg(39, ['top) or PUSH the turtle(s).'|Img]) :- getRulesImg(40, Img).
getRulesImg(40, ['- A turtle cannot move if the combined weight of turtles stacked above it'|Img]) :- getRulesImg(41, Img).
getRulesImg(41, ['equals or exceeds its strength. For example, a turtle with strength 3'|Img]) :- getRulesImg(42, Img).
getRulesImg(42, ['cannot move if it has 2 and 1 stacked on top.'|Img]) :- getRulesImg(43, Img).
getRulesImg(43, ['- You cannot undo your opponent\'s last move. This means returning the'|Img]) :- getRulesImg(44, Img).
getRulesImg(44, ['board to its exact prior state is illegal.'|Img]) :- getRulesImg(45, Img).
getRulesImg(45, [''|Img]) :- getRulesImg(46, Img).
getRulesImg(46, ['PUSHING:'|Img]) :- getRulesImg(47, Img).
getRulesImg(47, ['- A turtle that moves into a space occupied by another turtle PUSHES it if'|Img]) :- getRulesImg(48, Img).
getRulesImg(48, ['the moving turtle\'s STRENGTH is greater than or equal to the combined'|Img]) :- getRulesImg(49, Img).
getRulesImg(49, ['weight of the other turtle and any turtles stacked above it.'|Img]) :- getRulesImg(50, Img).
getRulesImg(50, ['- The pushed turtle moves ONE SPACE in the direction of movement.'|Img]) :- getRulesImg(51, Img).
getRulesImg(51, [''|Img]) :- getRulesImg(52, Img).
getRulesImg(52, ['EXAMPLES:'|Img]) :- getRulesImg(53, Img).
getRulesImg(53, ['- A turtle with strength 4 pushes a stack of weight 2+1.'|Img]) :- getRulesImg(54, Img).
getRulesImg(54, ['- A turtle with strength 2 CANNOT push a stack of weight 2+1.'|Img]) :- getRulesImg(55, Img).
getRulesImg(55, [''|Img]) :- getRulesImg(56, Img).
getRulesImg(56, ['CLIMBING:'|Img]) :- getRulesImg(57, Img).
getRulesImg(57, ['- A turtle that moves into a space occupied by a LARGER turtle CLIMBS onto'|Img]) :- getRulesImg(58, Img).
getRulesImg(58, ['the larger turtle\'s back, stacking on top of it.'|Img]) :- getRulesImg(59, Img).
getRulesImg(59, ['- Whenever a turtle moves, any turtles stacked on top of it move along'|Img]) :- getRulesImg(60, Img).
getRulesImg(60, ['with it.'|Img]) :- getRulesImg(61, Img).
getRulesImg(61, [''|Img]) :- getRulesImg(62, Img).
getRulesImg(62, ['CLIMBING AND PUSHING TOGETHER:'|Img]) :- getRulesImg(63, Img).
getRulesImg(63, ['- A turtle moving into a stack of turtles doesn\'t always go to the very'|Img]) :- getRulesImg(64, Img).
getRulesImg(64, ['top of the stack. It might climb on a turtle inside the stack, pushing any'|Img]) :- getRulesImg(65, Img).
getRulesImg(65, ['turtles above it.'|Img]) :- getRulesImg(66, Img).
getRulesImg(66, ['- The following rules apply:'|Img]) :- getRulesImg(67, Img).
getRulesImg(67, ['  1. The moving turtle must be small enough to climb the turtle in the'|Img]) :- getRulesImg(68, Img).
getRulesImg(68, ['  stack.'|Img]) :- getRulesImg(69, Img).
getRulesImg(69, ['  2. The moving turtle must be strong enough to push the combined weight'|Img]) :- getRulesImg(70, Img).
getRulesImg(70, ['  of any turtles above the turtle it climbs.'|Img]) :- getRulesImg(71, Img).
getRulesImg(71, [''|Img]) :- getRulesImg(72, Img).
getRulesImg(72, ['RETURNING TO THE NEST:'|Img]) :- getRulesImg(73, Img).
getRulesImg(73, ['- A turtle is returned to its owner\'s nest if it is pushed or carried:'|Img]) :- getRulesImg(74, Img).
getRulesImg(74, ['  1. Off one of the sides of the board.'|Img]) :- getRulesImg(75, Img).
getRulesImg(75, ['  2. Off its owner\'s end of the board.'|Img]) :- getRulesImg(76, Img).
getRulesImg(76, ['  3. Into a space it can\'t move to.'|Img]) :- getRulesImg(77, Img).
getRulesImg(77, ['- Any turtles stacked on top of a returning turtle also get returned'|Img]) :- getRulesImg(78, Img).
getRulesImg(78, ['cannot be returned.'|Img]) :- getRulesImg(79, Img).
getRulesImg(79, [''|Img]) :- getRulesImg(80, Img).
getRulesImg(80, ['--------------------------------------------------------------------------'|Img]) :- getRulesImg(81, Img).
getRulesImg(81, [''|Img]) :- getRulesImg(82, Img).
getRulesImg(82, ['END OF GAME:'|Img]) :- getRulesImg(83, Img).
getRulesImg(83, ['- When a turtle moves off the far end of the board, it becomes no longer'|Img]) :- getRulesImg(84, Img).
getRulesImg(84, ['available to play. It has scored.'|Img]) :- getRulesImg(85, Img).
getRulesImg(85, ['- The first player to score any three of their turtles wins.'|Img]) :- getRulesImg(86, Img).
getRulesImg(86, [''|Img]) :- getRulesImg(87, Img).
getRulesImg(87, ['FOR RULES AND QUESTIONS:'|Img]) :- getRulesImg(88, Img).
getRulesImg(88, ['Visit https://turtlesgame.xyz/'|Img]) :- getRulesImg(89, Img).
getRulesImg(89, [''|Img]).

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
getBoardMenuImg(Player1, Player2, Size, Turtles, WaitAI, Img) :- getBoardMenuImg(1, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(1, Player1, Player2, Size, Turtles, WaitAI, [''|Img]) :- getBoardMenuImg(2, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(2, Player1, Player2, Size, Turtles, WaitAI, ['~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~'|Img]) :- getBoardMenuImg(3, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(3, Player1, Player2, Size, Turtles, WaitAI, ['        .         PLAYER  1                PLAYER  2         .  __      '|Img]) :- getBoardMenuImg(4, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(4, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(1, Player1, Player2, '             ', '      ', '      /o \\/    ', Str), getBoardMenuImg(5, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(5, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(2, Player1, Player2, '         .   ', '      ', '      \\__/\\    ', Str), getBoardMenuImg(6, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(6, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(3, Player1, Player2, '     \\   .   ', '      ', '               ', Str), getBoardMenuImg(7, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(7, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(4, Player1, Player2, '     /\\ .    ', '      ', '               ', Str), getBoardMenuImg(8, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(8, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(5, Player1, Player2, '   >=)\'>     ', '      ', '               ', Str), getBoardMenuImg(9, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(9, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(6, Player1, Player2, '     \\/      ', '  VS  ', '   .           ', Str), getBoardMenuImg(10, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(10, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(7, Player1, Player2, '     /       ', '      ', '    .   __     ', Str), getBoardMenuImg(11, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(11, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(8, Player1, Player2, '             ', '      ', '       <\'_><   ', Str), getBoardMenuImg(12, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(12, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(9, Player1, Player2, '             ', '      ', '        `      ', Str), getBoardMenuImg(13, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(13, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(10, Player1, Player2, '    (        ', '      ', '               ', Str), getBoardMenuImg(14, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(14, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardMenuPlayerLine(11, Player1, Player2, '     )  /,   ', '      ', '   (           ', Str), getBoardMenuImg(15, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(15, Player1, Player2, Size, Turtles, WaitAI, ['    (  <\')=<   (    ,/.                                      )          '|Img]) :- getBoardMenuImg(16, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(16, Player1, Player2, Size, Turtles, WaitAI, ['     )     (    ) <\')  `=<   (S)tart Game              )    (           '|Img]) :- getBoardMenuImg(17, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(17, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getBoardSizeStr(Size, SizeStr), atom_concat('    (       )  (   ``\\``  (B)oard Size: ', SizeStr, Str1), atom_concat(Str1, '       (      )          ', Str), getBoardMenuImg(18, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(18, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :- getFormatedNumber_len2(Turtles, TurtlesStr), atom_concat('    (      (    )            (T)urtles: ', TurtlesStr, Str1), atom_concat(Str1, '             )    (           ', Str), getBoardMenuImg(19, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(19, 1, 1, Size, Turtles, WaitAI, ['_____)______)__(______________________________________(______)__________'|Img]) :- getBoardMenuImg(20, 1, 1, Size, Turtles, WaitAI, Img).
getBoardMenuImg(19, Player1, Player2, Size, Turtles, WaitAI, [Str|Img]) :-
    if_then_else(WaitAI, (WaitAIStr = 'TRUE '), (WaitAIStr = 'FALSE')),
    atom_concat('     )      )  (       (P)ause on AI play: ', WaitAIStr, Partial),
    atom_concat(Partial, '      (      )          ', Str),
    getBoardMenuImg(20, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(20, 1, 1, Size, Turtles, WaitAI, [''|Img]) :- getBoardMenuImg(21, 1, 1, Size, Turtles, WaitAI, Img).
getBoardMenuImg(20, Player1, Player2, Size, Turtles, WaitAI, ['____(______(____)______________________________________)____(___________'|Img]) :- getBoardMenuImg(21, Player1, Player2, Size, Turtles, WaitAI, Img).
getBoardMenuImg(21, 1, 1, _, _, _, ['']).
getBoardMenuImg(21, _, _, _, _, _, ['','']).

% Gets the Winner screen Based on who was playing and who won.
getWinnerImg('AI1', 'H', _, Img) :- getWinnerImg(1, 'AI', Img).
getWinnerImg('AI2', 'H', _, Img) :- getWinnerImg(1, 'AI', Img).
getWinnerImg('AI3', 'H', _, Img) :- getWinnerImg(1, 'AI', Img).
getWinnerImg('H', 'AI1', _, Img) :- getWinnerImg(1, 'H', Img).
getWinnerImg('H', 'AI2', _, Img) :- getWinnerImg(1, 'H', Img).
getWinnerImg('H', 'AI3', _, Img) :- getWinnerImg(1, 'H', Img).
getWinnerImg(_, _, Player, Img) :- getWinnerImg(1, Player, Img).

getWinnerImg(1, 'AI', ['                                     )'|Img]) :- getWinnerImg(2, 'AI', Img).
getWinnerImg(2, 'AI', ['                            )      ((     ('|Img]) :- getWinnerImg(3, 'AI', Img).
getWinnerImg(3, 'AI', ['                           (        ))     )'|Img]) :- getWinnerImg(4, 'AI', Img).
getWinnerImg(4, 'AI', ['                    )       )      //     ('|Img]) :- getWinnerImg(5, 'AI', Img).
getWinnerImg(5, 'AI', ['               _   (        __    (     ~->>'|Img]) :- getWinnerImg(6, 'AI', Img).
getWinnerImg(6, 'AI', ['        ,-----\' |__,_~~___<\'__`)-~__--__-~->> <'|Img]) :- getWinnerImg(7, 'AI', Img).
getWinnerImg(7, 'AI', ['        | //  : | -__   ~__ o)____)),__ - \'> >-  >'|Img]) :- getWinnerImg(8, 'AI', Img).
getWinnerImg(8, 'AI', ['        | //  : |- \\_ \\ -\\_\\ -\\ \\ \\ ~\\_  \\ ->> - ,  >>'|Img]) :- getWinnerImg(9, 'AI', Img).
getWinnerImg(9, 'AI', ['        | //  : |_~_\\ -\\__\\ \\~\'\\ \\ \\, \\__ . -<-  >>'|Img]) :- getWinnerImg(10, 'AI', Img).
getWinnerImg(10, 'AI', ['        `-----._| `  -__`-- - ~~ -- ` --~> >'|Img]) :- getWinnerImg(11, 'AI', Img).
getWinnerImg(11, 'AI', ['         _/___\\_    //)_`//  | ||]'|Img]) :- getWinnerImg(12, 'AI', Img).
getWinnerImg(12, 'AI', ['   _____[_______]_[~~-_ (.L_/  ||'|Img]) :- getWinnerImg(13, 'AI', Img).
getWinnerImg(13, 'AI', ['  [____________________]\' `\\_,/\'/'|Img]) :- getWinnerImg(14, 'AI', Img).
getWinnerImg(14, 'AI', ['    ||| /          |||  ,___,\'./'|Img]) :- getWinnerImg(15, 'AI', Img).
getWinnerImg(15, 'AI', ['    ||| \\          |||,\'______|'|Img]) :- getWinnerImg(16, 'AI', Img).
getWinnerImg(16, 'AI', ['    ||| /          /|| I==||'|Img]) :- getWinnerImg(17, 'AI', Img).
getWinnerImg(17, 'AI', ['    ||| \\       __/_||  __||__'|Img]) :- getWinnerImg(18, 'AI', Img).
getWinnerImg(18, 'AI', ['-----||-/------`-._/||-o--o---o---'|Img]) :- getWinnerImg(19, 'AI', Img).
getWinnerImg(19, 'AI', ['  ~~~~~\''|Img]) :- getWinnerImg(20, 'AI', Img).
getWinnerImg(20, 'AI', ['      You were burned by AI']).

getWinnerImg(1, 'H', ['                                  .\'\'.'|Img]) :- getWinnerImg(2, 'H', Img).
getWinnerImg(2, 'H', ['       .\'\'.      .        *\'\'*    :_\\/_:     .'|Img]) :- getWinnerImg(3, 'H', Img).
getWinnerImg(3, 'H', ['      :_\\/_:   _\\(/_  .:.*_\\/_*   : /\\ :  .\'.:.\'.'|Img]) :- getWinnerImg(4, 'H', Img).
getWinnerImg(4, 'H', ['  .\'\'.: /\\ :    /)\\   \':\'* /\\ *  : \'..\'.  -=:o:=-'|Img]) :- getWinnerImg(5, 'H', Img).
getWinnerImg(5, 'H', [' :_\\/_:\'.:::.  | \' *\'\'*    * \'.\\\'/.\'_\\(/_\'.\':\'.\''|Img]) :- getWinnerImg(6, 'H', Img).
getWinnerImg(6, 'H', [' : /\\ : :::::  =  *_\\/_*     -= o =- /)\\    \'  *'|Img]) :- getWinnerImg(7, 'H', Img).
getWinnerImg(7, 'H', ['  \'..\'  \':::\' === * /\\ *     .\'/.\\\'.  \' ._____'|Img]) :- getWinnerImg(8, 'H', Img).
getWinnerImg(8, 'H', ['      *        |   *..*         :       |.   |\' .---"|'|Img]) :- getWinnerImg(9, 'H', Img).
getWinnerImg(9, 'H', ['        *      |     _           .--\'|  ||   | _|    |'|Img]) :- getWinnerImg(10, 'H', Img).
getWinnerImg(10, 'H', ['        *      |  .-\'|       __  |   |  |    ||      |'|Img]) :- getWinnerImg(11, 'H', Img).
getWinnerImg(11, 'H', ['     .-----.   |  |\' |  ||  |  | |   |  |    ||      |'|Img]) :- getWinnerImg(12, 'H', Img).
getWinnerImg(12, 'H', [' ___\'       \' /"\\ |  \'-."".    \'-\'   \'-.\'    \'`      |____'|Img]) :- getWinnerImg(13, 'H', Img).
getWinnerImg(13, 'H', ['~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~'|Img]) :- getWinnerImg(14, 'H', Img).
getWinnerImg(14, 'H', ['  &                    ~-~-~-~-~-~-~-~-~-~   /|'|Img]) :- getWinnerImg(15, 'H', Img).
getWinnerImg(15, 'H', ['          )      ~-~-~-~-~-~-~-~  /|~       /_|\\'|Img]) :- getWinnerImg(16, 'H', Img).
getWinnerImg(16, 'H', ['        _-H-__  -~-~-~-~-~-~     /_|\\    -~======-~'|Img]) :- getWinnerImg(17, 'H', Img).
getWinnerImg(17, 'H', ['~-\\XXXXXXXXXX/~     ~-~-~-~     /__|_\\ ~-~-~-~'|Img]) :- getWinnerImg(18, 'H', Img).
getWinnerImg(18, 'H', ['~-~-~-~-~-~    ~-~~-~-~-~-~    ========  ~-~-~-~'|Img]) :- getWinnerImg(19, 'H', Img).
getWinnerImg(19, 'H', ['        The world has not been dominated by AI']).

getWinnerImg(1, Player, ['     _______________'|Img]) :- getWinnerImg(2, Player, Img).
getWinnerImg(2, Player, ['    |@@@@|     |####|'|Img]) :- getWinnerImg(3, Player, Img).
getWinnerImg(3, Player, ['    |@@@@|     |####|'|Img]) :- getWinnerImg(4, Player, Img).
getWinnerImg(4, Player, ['    |@@@@|     |####|'|Img]) :- getWinnerImg(5, Player, Img).
getWinnerImg(5, Player, ['    \\@@@@|     |####/'|Img]) :- getWinnerImg(6, Player, Img).
getWinnerImg(6, Player, ['     \\@@@|     |###/'|Img]) :- getWinnerImg(7, Player, Img).
getWinnerImg(7, Player, ['      `@@|_____|##\''|Img]) :- getWinnerImg(8, Player, Img).
getWinnerImg(8, Player, ['           (O)'|Img]) :- getWinnerImg(9, Player, Img).
getWinnerImg(9, Player, ['        .-\'\'\'\'\'-.'|Img]) :- getWinnerImg(10, Player, Img).
getWinnerImg(10, Player, ['      .\'  * * *  `.'|Img]) :- getWinnerImg(11, Player, Img).
getWinnerImg(11, Player, ['     :  *       *  :'|Img]) :- getWinnerImg(12, Player, Img).
getWinnerImg(12, Player, [Str|Img]) :- int_to_char(Player, PlayerStr), atom_concat('    : ~  Player ', PlayerStr, Partial), atom_concat(Partial, ' ~ :', Str), getWinnerImg(13, Player, Img).
getWinnerImg(13, Player, ['     :  *       *  :'|Img]) :- getWinnerImg(14, Player, Img).
getWinnerImg(14, Player, ['      `.  * * *  .\''|Img]) :- getWinnerImg(15, Player, Img).
getWinnerImg(15, _, ['        `-.....-\'']).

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

% Formats a number to an atom of length 2
getFormatedNumber_len2(Number, FormatedNumber) :-
    Number < 9,
    Number >= 0,
    number_chars(Number, NumberCodes),
    append(NumberCodes, [' '], FormatedCodes),
    atom_chars(FormatedNumber, FormatedCodes).

getFormatedNumber_len2(Number, FormatedNumber) :-
    Number > 9,
    Number =< 99,
    number_chars(Number, NumberCodes),
    atom_chars(FormatedNumber, NumberCodes).

% Adds space pading to an atom so that it becomes the given length
padString(Str, Length, PaddedStr) :-
    atom_chars(Str, StrChars),
    length(StrChars, CurrentLength),
    PaddingLength is Length - CurrentLength,
    length(Padding, PaddingLength),
    maplist(=(' '), Padding),
    append(StrChars, Padding, FinalChars),
    atom_chars(PaddedStr, FinalChars).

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
    (      (    )            (T)urtles: 5              )    (           
_____)______)__(______________________________________(______)__________


     )      )  (       (P)ause on AI play: false      (      )          
____(______(____)______________________________________)____(___________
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
      You were burned by AI
*/
/*
                                  .''.
       .''.      .        *''*    :_\/_:     .
      :_\/_:   _\(/_  .:.*_\/_*   : /\ :  .'.:.'.
  .''.: /\ :    /)\   ':'* /\ *  : '..'.  -=:o:=-
 :_\/_:'.:::.  | ' *''*    * '.\'/.'_\(/_'.':'.'
 : /\ : :::::  =  *_\/_*     -= o =- /)\    '  *
  '..'  ':::' === * /\ *     .'/.\'.  ' ._____
      *        |   *..*         :       |.   |' .---"|
        *      |     _           .--'|  ||   | _|    |
        *      |  .-'|       __  |   |  |    ||      |
     .-----.   |  |' |  ||  |  | |   |  |    ||      |
 ___'       ' /"\ |  '-."".    '-'   '-.'    '`      |____
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
  &                    ~-~-~-~-~-~-~-~-~-~   /|
          )      ~-~-~-~-~-~-~-~  /|~       /_|\
        _-H-__  -~-~-~-~-~-~     /_|\    -~======-~
~-\XXXXXXXXXX/~     ~-~-~-~     /__|_\ ~-~-~-~
~-~-~-~-~-~    ~-~~-~-~-~-~    ========  ~-~-~-~
        The world has not been dominated by AI
*/
/*
     _______________
    |@@@@|     |####|
    |@@@@|     |####|
    |@@@@|     |####|
    \@@@@|     |####/
     \@@@|     |###/
      `@@|_____|##'
           (O)
        .-'''''-.
      .'  * * *  `.
     :  *       *  :
    : ~  Player N ~ :
     :  *       *  :
      `.  * * *  .'
        `-.....-'
*/
/*
PLAYTIME: 15 MINUTES
PLAYERS: 2

--------------------------------------------------------------------------

DEFINITIONS:
- Each player has N turtles (by default 5) of their color, WHITE or BLACK
- Each turtle bears a single number representing three attributes at once:
  - STRENGTH
  - SIZE
  - WEIGHT
- The goal of the game is to be the first player to get three of their
turtles past their opponent’s end of the board.

--------------------------------------------------------------------------

GAMEPLAY:
- Turtles on the board interact by PUSHING and STACKING on top of each
other, depending on their attributes (numbers). You’ll have to use these
behaviors to your advantage to win.
- Starting with White, players alternate taking turns moving one turtle
per turn.

MOVING:
Each turn, move one turtle in one of three ways:
1. FORWARD MOVEMENT:
   - Move a turtle from your nest onto the board (HATCHING). It must move
   to one of the first spaces closest to you.
2. BOARD MOVEMENT:
   - Move one of your turtles already on the board to an adjacent,
   non-diagonal space on the board.
3. SCORING MOVES:
   - Move one of your turtles on the far end of the board off the board
   (gain one point).

MOVEMENT REQUIREMENTS:
- If moving into an occupied space, the turtle must either CLIMB (stack on
top) or PUSH the turtle(s).
- A turtle cannot move if the combined weight of turtles stacked above it
equals or exceeds its strength. For example, a turtle with strength 3
cannot move if it has 2 and 1 stacked on top.
- You cannot undo your opponent’s last move. This means returning the
board to its exact prior state is illegal.

PUSHING:
- A turtle that moves into a space occupied by another turtle PUSHES it if
the moving turtle’s STRENGTH is greater than or equal to the combined
weight of the other turtle and any turtles stacked above it.
- The pushed turtle moves ONE SPACE in the direction of movement.

EXAMPLES:
- A turtle with strength 4 pushes a stack of weight 2+1.
- A turtle with strength 2 CANNOT push a stack of weight 2+1.

CLIMBING:
- A turtle that moves into a space occupied by a LARGER turtle CLIMBS onto
the larger turtle’s back, stacking on top of it.
- Whenever a turtle moves, any turtles stacked on top of it move along
with it.

CLIMBING AND PUSHING TOGETHER:
- A turtle moving into a stack of turtles doesn’t always go to the very
top of the stack. It might climb on a turtle inside the stack, pushing any
turtles above it.
- The following rules apply:
  1. The moving turtle must be small enough to climb the turtle in the
  stack.
  2. The moving turtle must be strong enough to push the combined weight
  of any turtles above the turtle it climbs.

RETURNING TO THE NEST:
- A turtle is returned to its owner’s nest if it is pushed or carried:
  1. Off one of the sides of the board.
  2. Off its owner’s end of the board.
  3. Into a space it can't move to.
- Any turtles stacked on top of a returning turtle also get returned
cannot be returned.

--------------------------------------------------------------------------

END OF GAME:
- When a turtle moves off the far end of the board, it becomes no longer
available to play. It has scored.
- The first player to score any three of their turtles wins.

FOR RULES AND QUESTIONS:
Visit https://turtlesgame.xyz/
*/