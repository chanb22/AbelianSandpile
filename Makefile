# Generic Makefile for C
# Author: Unays Bhad (BHDUNA001)
# Date: 25 May 2025

all: serial omp mpi hybrid

serial: serial.c
	gcc -O2 serial.c -o serial

omp: omp.c
	gcc -O2 -fopenmp omp.c -o omp

mpi: mpi.c
	mpicc -O2 mpi.c -o mpi

hybrid: hybrid.c
	mpicc -O2 -fopenmp hybrid.c -o hybrid

benchmark: all
	./automate_benchmarking.sh

clean:
	rm -f serial omp mpi hybrid *.o *.out *.ppm *.csv
