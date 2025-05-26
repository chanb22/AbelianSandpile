# Generic Makefile for C
# Author: Unays Bhad (BHDUNA001)
# Date: 25 May 2025

main: main.c
	gcc main.c -o main

run: main
	./main

clean:
	rm -f main *.o
