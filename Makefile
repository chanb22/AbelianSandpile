# Generic Makefile for C
# Author: Unays Bhad (BHDUNA001)
# Date: 25 May 2025

all: main main-omp

main: main.c
	gcc main.c -o main

main-omp: main-omp.c
	gcc main-omp.c -o main-omp -fopenmp

benchmark: all
	./automate_benchmarking.sh

clean:
	rm -f main main-omp *.o *.ppm
