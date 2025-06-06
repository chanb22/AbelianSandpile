# Generic Makefile for C
# Author: Unays Bhad (BHDUNA001)
# Date: 25 May 2025

main: main.c
	gcc -O2 main.c -o main

run: main
	./main -s 128 128

test: main
	./main -s 513 513

benchmark: main
	./main -s 32 32
	./main -s 64 64
	./main -s 128 128
	./main -s 256 256
	./main -s 512 512
clean:
	rm -f main *.o *.ppm
