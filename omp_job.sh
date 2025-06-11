#!/bin/bash
#PBS -P WCHPC
#PBS -N abelian_omp
#PBS -l select=1:ncpus=24:mpiprocs=24:mem=4gb
#PBS -l walltime=01:15:00
#PBS -q smp
#PBS -m abe
#PBS -M bllcha013@myuct.ac.za
#PBS -r n
#PBS -o /mnt/lustre/users/student06/omp_out
#PBS -e /mnt/lustre/users/student06/omp_error

module purge
module load chpc/parallel_studio_xe/18.0.2/2018.2.046
source /apps/compilers/intel/parallel_studio_xe_2018_update2/compilers_and_libraries_2018.2.199/linux/mpi/intel64/bin/mpivars.sh

cd $PBS_O_WORKDIR
cp $PBS_NODEFILE hostfile

#icc -std=c99 -O2 -fopenmp omp.c -o omp

./omp -s 32 32 -t 1
./omp -s 32 32 -t 2
./omp -s 32 32 -t 4
./omp -s 32 32 -t 8
./omp -s 32 32 -t 16
./omp -s 32 32 -t 24

./omp -s 64 64 -t 1
./omp -s 64 64 -t 2
./omp -s 64 64 -t 4
./omp -s 64 64 -t 8
./omp -s 64 64 -t 16
./omp -s 64 64 -t 24

./omp -s 128 128 -t 1
./omp -s 128 128 -t 2
./omp -s 128 128 -t 4
./omp -s 128 128 -t 8
./omp -s 128 128 -t 16
./omp -s 128 128 -t 24

./omp -s 256 256 -t 1
./omp -s 256 256 -t 2
./omp -s 256 256 -t 4
./omp -s 256 256 -t 8
./omp -s 256 256 -t 16
./omp -s 256 256 -t 24

./omp -s 256 256 -t 1
./omp -s 256 256 -t 2
./omp -s 256 256 -t 4
./omp -s 256 256 -t 8
./omp -s 256 256 -t 16
./omp -s 256 256 -t 24

./omp -s 384 384 -t 1
./omp -s 384 384 -t 2
./omp -s 384 384 -t 4
./omp -s 384 384 -t 8
./omp -s 384 384 -t 16
./omp -s 384 384 -t 24

./omp -s 512 512 -t 1
./omp -s 512 512 -t 2
./omp -s 512 512 -t 4
./omp -s 512 512 -t 8
./omp -s 512 512 -t 16
./omp -s 512 512 -t 24

./omp -s 768 768 -t 1
./omp -s 768 768 -t 2
./omp -s 768 768 -t 4
./omp -s 768 768 -t 8
./omp -s 768 768 -t 16
./omp -s 768 768 -t 24

./omp -s 1024 1024 -t 1
./omp -s 1024 1024 -t 2
./omp -s 1024 1024 -t 4
./omp -s 1024 1024 -t 8
./omp -s 1024 1024 -t 16
./omp -s 1024 1024 -t 24
