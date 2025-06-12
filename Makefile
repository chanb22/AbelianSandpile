# Generic Makefile for C
# Author: Unays Bhad (BHDUNA001)
# Date: 25 May 2025

all: serial omp mpi hybrid

serial: src/serial.c
	gcc -O2 src/serial.c -o serial

omp: src/omp.c
	gcc -O2 -fopenmp src/omp.c -o omp

mpi: src/mpi.c
	mpicc -O2 src/mpi.c -o mpi

hybrid: src/hybrid.c
	mpicc -O2 -fopenmp src/hybrid.c -o hybrid

benchmark: all
	./automate_benchmarking.sh

test: all
	./serial -s 64 64
	./omp -s 64 64 -t 2
	mpirun -np 2 ./mpi -s 64 64
	mpirun -np 2 ./hybrid -s 64 64 -t 2

clean:
	rm -f serial omp mpi hybrid *.o *.out *.ppm *.csv
