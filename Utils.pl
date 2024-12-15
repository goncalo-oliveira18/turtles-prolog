char_to_int(Char, Int) :-
    char_code(Char, Code),
    char_code('0', ZeroCode),
    Int is Code - ZeroCode.

max(X, Y, X) :- X >= Y.
max(X, Y, Y) :- X < Y.

% min(Value1, Value2, minimum of the two values)
min(X, Y, X) :- X =< Y.
min(X, Y, Y) :- X > Y.
