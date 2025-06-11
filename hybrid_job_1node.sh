#!/bin/bash
#PBS -P WCHPC
#PBS -N abelian_mpi
#PBS -l select=1:ncpus=24:mpiprocs=24:mem=4gb
#PBS -l walltime=01:00:00
#PBS -q smp
#PBS -m abe
#PBS -M bllcha013@myuct.ac.za
#PBS -r n
#PBS -o /mnt/lustre/users/student06/hybrid1_out
#PBS -e /mnt/lustre/users/student06/hybrid1_error

module purge
module load chpc/parallel_studio_xe/18.0.2/2018.2.046
source /apps/compilers/intel/parallel_studio_xe_2018_update2/compilers_and_libraries_2018.2.199/linux/mpi/intel64/bin/mpivars.sh

cd $PBS_O_WORKDIR
cp $PBS_NODEFILE hostfile

#mpicc -std=c99 -O2 -fopenmp hybrid.c -o hybrid

mpirun -np 1 ./hybrid -s 32 32 -t 24
mpirun -np 24 ./hybrid -s 32 32 -t 1

mpirun -np 1 ./hybrid -s 64 64 -t 24
mpirun -np 24 ./hybrid -s 64 64 -t 1

mpirun -np 1 ./hybrid -s 128 128 -t 24
mpirun -np 24 ./hybrid -s 128 128 -t 1

mpirun -np 1 ./hybrid -s 256 256 -t 24
mpirun -np 24 ./hybrid -s 256 256 -t 1

mpirun -np 1 ./hybrid -s 384 384 -t 24
mpirun -np 24 ./hybrid -s 384 384 -t 1

mpirun -np 1 ./hybrid -s 512 512 -t 24
mpirun -np 24 ./hybrid -s 512 512 -t 1

mpirun -np 1 ./hybrid -s 768 768 -t 24
mpirun -np 24 ./hybrid -s 768 768 -t 1

mpirun -np 1 ./hybrid -s 1024 1024 -t 24
mpirun -np 24 ./hybrid -s 1024 1024 -t 1
