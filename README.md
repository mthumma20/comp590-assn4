# Erlang Assignment 4 

Tracy Dang, Bennett Rakower, Megha Thumma

## chain_servers.erl

The chain_servers module creates a chain of three server processes that communicate with each other. The program begins in `start/0`, which creates the three servers and ask the user for input.

Each server looks at the incoming messages and  handles the message or passes it down the chain. All servers continue to run until they receive `halt`.

We decided to personalize the program by naming the server system MBT (Megha, Benny, Tracy) in the startup message. We also added fun messages when the server is running depending on the input. 

## serv1

The serv1 process handles arithmetic tuple messages and if a message does not match these patterns it is forwarded to `serv2`.

## serv2

The serv2 process handles list messages. If the message does not match these patterns it is forwarded to `serv3`.

## serv3

The serv3 process handles any unprocessed messagges.


## testing

We were able to compile and test the program using different tuples and during testing, we realized that the div must be written in quotes  like `div`.


