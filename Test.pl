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

/*  Helper to sort,
    from high to low Depth,
    then from low to high height,
    then from low to high X.
*/
pivoting(_, [], [], []).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G) :- D = HD, Y = HY, X > HX, pivoting((HX, HY, HD, HN), T, L, G).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G) :- D = HD, Y > HY, pivoting((HX, HY, HD, HN), T, L, G).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], [(X, Y, D, N)|L], G) :- D < HD, pivoting((HX, HY, HD, HN), T, L, G).
pivoting((HX, HY, HD, HN), [(X, Y, D, N)|T], L, [(X, Y, D, N)|G]) :- pivoting((HX, HY, HD, HN), T, L, G).

% quickSortGame(Game, Sorted Game)
/*  Quick sort algoritm to sort the Game,
    from high to low Depth,
    then from low to high height,
    then from low to high X.
*/
quickSortGame(List, Sorted) :- quickSortGame(List, [], Sorted).
quickSortGame([], Acc, Acc).
quickSortGame([H|T],Acc,Sorted) :-
    pivoting(H, T, L1, L2),
    quickSortGame(L1, Acc, Sorted1),
    quickSortGame(L2, [H|Sorted1], Sorted).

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

% computeGameImg(Sorted Game, (_, _, _, Game Image))
% Compute the full image of the game state.
computeGameImg([(X1, Y1, D1, B1) | []], (X1, Y1, D1, B1)).
computeGameImg([(X1, Y1, D1, B1) | Tail], (XR, YR, DR, Img)) :-
    computeGameImg(Tail, (X2, Y2, D2, B2)),
    min(X1, X2, XR),
    min(Y1, Y2, YR),
    min(D1, D2, DR),
    overlapBlocks((X1, Y1, D1, B1), (X2, Y2, D2, B2), Img).

% min(Value1, Value2, minimum of the two values)
min(A, B, A) :- A < B.
min(A, B, B) :- A >= B.

% getGameImg(Game, Length, Height, Depth, Game Image)
% Gets the full game state image.
% Game = [Turtle, Turtle, ...]
% Turtle = (X, Y, D, N, T)  | Y = Height, D = Depth, N = turtle number in character form Ex.: N = '2', T = team 1 (white) or 2 (black)
% Coordinates start at 1,1,1
getGameImg(Game, Length, Height, Depth, GameImg) :-
    maplist(getBlock, Game, Blocks),
    completeGameBlocks(Blocks, Depth, Length, CompletedBlocks),
    quickSortGame(CompletedBlocks, Sorted),
    reverse(Sorted, R),
    computeGameImg(R, (_, _, _, GameImg)).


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

/*

% + Depth, - Spacing | Depth from 0 to 3
spacing(0, '').
spacing(D, S) :- Dcount is D - 1, spacing(Dcount, Scur), atom_concat(Scur, '      ', S).

cube(N) :- cube(1, N).

% Smal cube with + on the corners
cube(1, N) :- write('  + ------ +'), nl, cube(2, N).
cube(2, N) :- write(' /   '), write(N), write('    /|'), nl, cube(3, N).
cube(3, N) :- write('+ ------ + |'), nl, cube(4, N).
cube(4, N) :- write('|        |'), write(N), write('|'), nl, cube(5, N).
cube(5, N) :- write('|   '), write(N), write('    | +'), nl, cube(6, N).
cube(6, N) :- write('|        |/'), nl, cube(7, N).
cube(7, _) :- write('+ ------ +'), nl.

scube(N) :- scube(1, N).
% Small cube
scube(1, N) :- write('     ________'), nl, scube(2, N).
scube(2, N) :- write('   /   '), write(N), write('    /|'), nl, scube(3, N).
scube(3, N) :- write(' /_______ /  |'), nl, scube(4, N).
scube(4, N) :- write('|        |   |'), nl, scube(5, N).
scube(5, N) :- write('|        | '), write(N), write(' |'), nl, scube(6, N).
scube(6, N) :- write('|   '), write(N), write('    |   |'), nl, scube(7, N).
scube(7, N) :- write('|        |  /'), nl, scube(8, N).
scube(8, _) :- write('|________|/'), nl.

bcube(N) :- bcube(1, N).
% Big cube
bcube(1, N) :- write('       ____________'), nl, bcube(2, N).
bcube(2, N) :- write('     /            /|'), nl, bcube(3, N).
bcube(3, N) :- write('   /     '), write(N), write('      /  |'), nl, bcube(4, N).
bcube(4, N) :- write(' /___________ /    |'), nl, bcube(5, N).
bcube(5, N) :- write('|            |     |'), nl, bcube(6, N).
bcube(6, N) :- write('|            |  '), write(N), write('  |'), nl, bcube(7, N).
bcube(7, N) :- write('|            |     |'), nl, bcube(8, N).
bcube(8, N) :- write('|     '), write(N), write('      |     |'), nl, bcube(9, N).
bcube(9, N) :- write('|            |    /'), nl, bcube(10, N).
bcube(10, N) :- write('|            |  /'), nl, bcube(11, N).
bcube(11, _) :- write('|____________|/'), nl.


writeSpacing(D) :- spacing(D,S), write(S).

top(D) :- writeSpacing(D), write('       ____________'), nl.

squareTop(D) :- squareTop(2, D).
squareTop(0, D) :- writeSpacing(D), write('     /            /'), nl.
squareTop(1, D) :- squareTop(0, D), writeSpacing(D), write('   /            /'), nl.
squareTop(2, D) :- squareTop(1, D), writeSpacing(D), write(' /___________ /'), nl.

% Starts at 1, so with D = 3 it writes 3 squares, D = 0 breaks
writeBoard(0) :- write('Invalid board size'), nl.
writeBoard(D) :- writeBoard(D, D).
writeBoard(D, C) :- D = C, Dcount is (D - 1), top(Dcount), writeBoard(Dcount, C).
writeBoard(0, _) :- squareTop(0).
writeBoard(D, C) :- squareTop(D), Dcount is (D - 1), writeBoard(Dcount, C).



faceFront(1, _, '0', _, '').
faceFront(1, 0, _, _, '|            |     |').
faceFront(1, 1, N, _, Out) :- atom_concat(N, '  |', Concate), atom_concat('|            |  ', Concate, Out).
faceFront(1, 2, _, _, '|            |     |').
faceFront(1, 3, N, _, Out) :- atom_concat(N, '      |     |', Concate), atom_concat('|     ', Concate, Out).
faceFront(1, 4, _, _, '|            |    /').
faceFront(1, 5, _, _, '|            |  /').
faceFront(1, 6, _, _, '|____________|/').

faceFront(0, 1, '0', _, '       ______').
faceFront(0, 2, '0', _, '     /       ').
faceFront(0, 3, '0', DN, Out) :- atom_concat(DN, '    ', Concate), atom_concat('   /     ', Concate, Out).
faceFront(0, 6, '0', _, ' /___________').
faceFront(0, _, '0', _, _, '             ').

faceFront(0, 0, _, _, '|            ').
faceFront(0, 1, _, _, '|            ').
faceFront(0, 2, _, _, '|            ').
faceFront(0, 3, N, _, Out) :- atom_concat(N, '      ', Concate), atom_concat('|     ', Concate, Out).
faceFront(0, 4, _, _, '|            ').
faceFront(0, 5, _, _, '|            ').
faceFront(0, 6, _, _, '|____________').



drawFrontFace(Lnumber, Rnumber, LDnumber, RDnumber) :- drawFrontFace(0, Lnumber, Rnumber, LDnumber, RDnumber).
drawFrontFace(7, _, _, _, _). 
drawFrontFace(Line, Lnumber, Rnumber, LDnumber, RDnumber) :-
    faceFront(0, Line, Lnumber, LDnumber, Rleft),
    write(Rleft),
    faceFront(1, Line, Rnumber, RDnumber, Rright),
    write(Rright),
    nl,
    LineCount is (Line + 1),
    drawFrontFace(LineCount, Lnumber, Rnumber, LDnumber, RDnumber).


*/

bcube(N) :- bcube(1, N).
% Big cube
bcube(1, N) :- write('       ____________'), nl, bcube(2, N).
bcube(2, N) :- write('     /            /|'), nl, bcube(3, N).
bcube(3, N) :- write('   / * * '), write(N), write(' * *  /**|'), nl, bcube(4, N).
bcube(4, N) :- write(' /___________ /** *|'), nl, bcube(5, N).
bcube(5, N) :- write('|            |*   *|'), nl, bcube(6, N).
bcube(6, N) :- write('| *********  |* '), write(N), write(' *|'), nl, bcube(7, N).
bcube(7, N) :- write('| *       *  |*   *|'), nl, bcube(8, N).
bcube(8, N) :- write('| *   '), write(N), write('   *  |*   *|'), nl, bcube(9, N).
bcube(9, N) :- write('| *       *  |* **/'), nl, bcube(10, N).
bcube(10, N) :- write('| *********  |**/'), nl, bcube(11, N).
bcube(11, _) :- write('|____________|/'), nl.

bbcube(N) :- bbcube(1, N).
% Big cube
bbcube(1, N) :- write('       ____________'), nl, bbcube(2, N).
bbcube(2, N) :- write('     /            /|'), nl, bbcube(3, N).
bbcube(3, N) :- write('   /     '), write(N), write('      /  |'), nl, bbcube(4, N).
bbcube(4, N) :- write(' /___________ /    |'), nl, bbcube(5, N).
bbcube(5, N) :- write('|            |     |'), nl, bbcube(6, N).
bbcube(6, N) :- write('|            |  '), write(N), write('  |'), nl, bbcube(7, N).
bbcube(7, N) :- write('|            |     |'), nl, bbcube(8, N).
bbcube(8, N) :- write('|     '), write(N), write('      |     |'), nl, bbcube(9, N).
bbcube(9, N) :- write('|            |    /'), nl, bbcube(10, N).
bbcube(10, N) :- write('|            |  /'), nl, bbcube(11, N).
bbcube(11, _) :- write('|____________|/'), nl.

start(0) :- !.
start(D) :- spacing(D,S), write(S), nl.
