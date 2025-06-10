# Generic Makefile for C
# Author: Unays Bhad (BHDUNA001)
# Date: 25 May 2025

main: main.c
	gcc main.c -o main

main-omp: main-omp.c
	gcc main-omp.c -o main-omp -fopenmp

run: main main-omp
	./main -s 128 128
	./main-omp -s 128 128 -t 1
	./main-omp -s 128 128 -t 2
	./main-omp -s 128 128 -t 4
	./main-omp -s 128 128 -t 8
	./main-omp -s 128 128 -t 16
	./main-omp -s 128 128 -t 32
	./main-omp -s 128 128 -t 64

test: main
	./main -s 513 513

benchmark: main
	./main -s 32 32
	./main -s 64 64
	./main -s 128 128
	./main -s 256 256
	./main -s 512 512

clean:
	rm -f main main-omp *.o *.ppm
