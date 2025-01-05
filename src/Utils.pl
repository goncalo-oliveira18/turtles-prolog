/* Utils.pl */

char_to_int(Char, Int) :-
    nonvar(Char),
    atom_chars(Char, Codes),
    number_chars(Int, Codes), !.

int_to_char(Int, Char) :-
    nonvar(Int),
    number_chars(Int, Codes),
    atom_chars(Char, Codes), !.

% max(Value1, Value2, maximum of the two values)
max(X, Y, X) :- X >= Y.
max(X, Y, Y) :- X < Y.

% min(Value1, Value2, minimum of the two values)
min(X, Y, X) :- X =< Y.
min(X, Y, Y) :- X > Y.


% Base case: the maximum of a single-element list is that element itself
maxlist([X], X).

% Recursive case: the maximum of a list is the maximum between the head and the maximum of the tail
maxlist([Head|Tail], Max) :-
    maxlist(Tail, TailMax),  % Find the maximum of the tail
    max(Head, TailMax, Max).  % Max is the greater of Head and TailMax

% Base case: the minimum of a single-element list is that element itself
minlist([X], X).

% Recursive case: the minimum of a list is the minimum between the head and the minimum of the tail
minlist([Head|Tail], Min) :-
    minlist(Tail, TailMin),  % Find the minimum of the tail
    min(Head, TailMin, Min).  % Min is the greater of Head and TailMin

% Base case: the maximum of a single-element list is that element itself
maxlist_pairs([V-X], V-X).

% Recursive case: the maximum of a list is the maximum between the head value and the maximum value of the tail
maxlist_pairs([V-X|Tail], Max) :-
    maxlist_pairs(Tail, TailMax-TailY),  % Find the maximum value of the tail
    if_then_else(V > TailMax, Max = V-X, Max = TailMax-TailY).

% Base case: the minimum of a single-element list is that element itself
minlist_pairs([V-X], V-X).

% Recursive case: the minimum of a list is the minimum between the head value and the minimum value of the tail
minlist_pairs([V-X|Tail], Min) :-
    minlist_pairs(Tail, TailMin-TailY),  % Find the minimum value of the tail
    if_then_else(V < TailMin, Min = V-X, Min = TailMin-TailY).

% or predicate, true if any of the arguments is true
or(Arg1, _Arg2) :- Arg1, !.
or(_Arg1, Arg2) :- Arg2.

% if then predicate, if first argument is true, do the second argument
if_then(If, Then) :- If, Then.
if_then(If, _Then) :- (\+(If)).

% if then else predicate, if first argument is true, do the second argument, else do the third argument
if_then_else(If, Then, _Else) :- If, Then.
if_then_else(If, _Then, Else) :- (\+(If)), Else.