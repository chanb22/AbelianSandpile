#!/bin/bash
#PBS -P WCHPC
#PBS -N abelian_mpi
#PBS -l select=1:ncpus=24:mpiprocs=24:mem=4gb
#PBS -l walltime=01:15:00
#PBS -q smp
#PBS -m abe
#PBS -M bllcha013@myuct.ac.za
#PBS -r n
#PBS -o /mnt/lustre/users/student06/mpi1_out
#PBS -e /mnt/lustre/users/student06/mpi1_error

module purge
module load chpc/parallel_studio_xe/18.0.2/2018.2.046
source /apps/compilers/intel/parallel_studio_xe_2018_update2/compilers_and_libraries_2018.2.199/linux/mpi/intel64/bin/mpivars.sh

cd $PBS_O_WORKDIR
cp $PBS_NODEFILE hostfile

#mpicc -std=c99 -O2 mpi.c -o mpi

mpirun -np 1 ./mpi -s 32 32
mpirun -np 2 ./mpi -s 32 32
mpirun -np 4 ./mpi -s 32 32
mpirun -np 8 ./mpi -s 32 32
mpirun -np 16 ./mpi -s 32 32
mpirun -np 24 ./mpi -s 32 32

mpirun -np 1 ./mpi -s 64 64
mpirun -np 2 ./mpi -s 64 64
mpirun -np 4 ./mpi -s 64 64
mpirun -np 8 ./mpi -s 64 64
mpirun -np 16 ./mpi -s 64 64
mpirun -np 24 ./mpi -s 64 64

mpirun -np 1 ./mpi -s 128 128
mpirun -np 2 ./mpi -s 128 128
mpirun -np 4 ./mpi -s 128 128
mpirun -np 8 ./mpi -s 128 128
mpirun -np 16 ./mpi -s 128 128
mpirun -np 24 ./mpi -s 128 128

mpirun -np 1 ./mpi -s 256 256
mpirun -np 2 ./mpi -s 256 256
mpirun -np 4 ./mpi -s 256 256
mpirun -np 8 ./mpi -s 256 256
mpirun -np 16 ./mpi -s 256 256
mpirun -np 24 ./mpi -s 256 256

mpirun -np 1 ./mpi -s 384 384
mpirun -np 2 ./mpi -s 384 384
mpirun -np 4 ./mpi -s 384 384
mpirun -np 8 ./mpi -s 384 384
mpirun -np 16 ./mpi -s 384 384
mpirun -np 24 ./mpi -s 384 384

mpirun -np 1 ./mpi -s 512 512
mpirun -np 2 ./mpi -s 512 512
mpirun -np 4 ./mpi -s 512 512
mpirun -np 8 ./mpi -s 512 512
mpirun -np 16 ./mpi -s 512 512
mpirun -np 24 ./mpi -s 512 512

mpirun -np 1 ./mpi -s 768 768
mpirun -np 2 ./mpi -s 768 768
mpirun -np 4 ./mpi -s 768 768
mpirun -np 8 ./mpi -s 768 768
mpirun -np 16 ./mpi -s 768 768
mpirun -np 24 ./mpi -s 768 768

mpirun -np 1 ./mpi -s 1024 1024
mpirun -np 2 ./mpi -s 1024 1024
mpirun -np 4 ./mpi -s 1024 1024
mpirun -np 8 ./mpi -s 1024 1024
mpirun -np 16 ./mpi -s 1024 1024
mpirun -np 24 ./mpi -s 1024 1024
