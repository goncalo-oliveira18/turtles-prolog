char_to_int(Char, Int) :-
    char_code(Char, Code),
    char_code('0', ZeroCode),
    Int is Code - ZeroCode.

int_to_char(Int, Char) :-
    char_code('0', ZeroCode),
    Code is Int + ZeroCode,
    char_code(Char, Code).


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