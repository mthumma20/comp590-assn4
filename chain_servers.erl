%%%-------------------------------------------------
%%% chain_servers.erl
%%% Team Members:
%%% Megha Thumma
%%% Bennett Rakower
%%% Tracy Dang
%%%-------------------------------------------------

-module(chain_servers).
-export([start/0, serv1/1, serv2/1, serv3/0]).


start() ->
    io:format("Starting the MBT (Megha, Benny, Tracy) Server System...~n"),
    S3 = spawn(?MODULE, serv3, []),
    S2 = spawn(?MODULE, serv2, [S3]),
    S1 = spawn(?MODULE, serv1, [S2]),
    io:format("serv1 -> serv2 -> serv3 chain created!~n~n"),
    main_loop(S1).

main_loop(S1) ->
    Input = io:read("Enter message: "),
    case Input of
        {ok, all_done} ->
            io:format("main stopping. goodbye.~n");

        {ok, Msg} ->
            io:format("main sending message down the chain...~n"),
            S1 ! Msg,
            main_loop(S1);

        _ ->
            main_loop(S1)
    end.


serv1(Next) ->
    receive
        halt ->
            io:format("(serv1) Received halt, passing it on.~n"),
            Next ! halt,
            io:format("(serv1) shutting down.~n");

        {add, A, B} ->
            R = A + B,
            io:format("(serv1) ~p + ~p = ~p (too easy!)~n", [A, B, R]),
            serv1(Next);

        {sub, A, B} ->
            R = A - B,
            io:format("(serv1) ~p - ~p = ~p~n", [A, B, R]),
            serv1(Next);

        {mult, A, B} ->
            R = A * B,
            io:format("(serv1) ~p * ~p = ~p (wow those are huge numbers!!!!!)~n", [A, B, R]),
            serv1(Next);

        {'div', A, B} ->
            R = A / B,
            io:format("(serv1) ~p / ~p = ~p (division next....)~n", [A, B, R]),
            serv1(Next);

        {neg, A} ->
            R = -A,
            io:format("(serv1) flipping sign: ~p becomes ~p~n", [A, R]),
            serv1(Next);

        {sqrt, A} ->
            R = math:sqrt(A),
            io:format("(serv1) square root o'clock!!!!!!: sqrt(~p) = ~p~n", [A, R]),
            serv1(Next);

        Msg ->
            io:format("(serv1) sending it down...~n"),
            Next ! Msg,
            serv1(Next)
    end.


serv2(Next) ->
    receive
        halt ->
            io:format("(serv2) Received halt. forwarding down chain...~n"),
            Next ! halt,
            io:format("(serv2) signing off.~n");

        List when is_list(List) ->
            io:format("(serv2) received! next, inspection...~n"),
            handle_list(List, Next),
            serv2(Next);

        Msg ->
            io:format("(serv2) sending onward.~n"),
            Next ! Msg,
            serv2(Next)
    end.

handle_list([], Next) ->
    io:format("(serv2) empty list :( ~n"),
    Next ! [];

handle_list([Head | Tail], Next) ->
    if
        is_number(Head) ->
            if
                is_integer(Head) ->
                    Sum = sum_list([Head | Tail], 0),
                    io:format("(serv2) sum = ~p (adding!)~n", [Sum]);
                true ->
                    Prod = product_list([Head | Tail], 1),
                    io:format("(serv2) product = ~p (multiplying!)~n", [Prod])
            end;
        true ->
            io:format("(serv2) First element is not a number, passing it on.~n"),
            Next ! [Head | Tail]
    end.


sum_list([], Acc) ->
    Acc;
sum_list([H | T], Acc) ->
    sum_list(T, Acc + H).

product_list([], Acc) ->
    Acc;
product_list([H | T], Acc) ->
    product_list(T, Acc * H).


serv3() ->
    io:format("(serv3) last stop of the chain is ready.~n"),
    serv3_loop(0).

serv3_loop(Count) ->
    receive
        halt ->
            io:format("(serv3) total unhandled: ~p~n", [Count]),
            io:format("(serv3) end of the line. goodbye.~n");

        {error, Reason} ->
            io:format("(serv3) error detected: ~p~n", [Reason]),
            serv3_loop(Count);

        Msg ->
            io:format("(serv3) Not handled: ~p (count = ~p)~n", [Msg, Count+1]),
            serv3_loop(Count + 1)
    end.