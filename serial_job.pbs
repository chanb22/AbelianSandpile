#!/bin/bash
#PBS -P WCHPC
#PBS -N abelian_serial
#PBS -l select=1:ncpus=1:mpiprocs=1:mem=1gb
#PBS -l walltime=00:45:00
#PBS -q serial
#PBS -m abe
#PBS -M bllcha013@myuct.ac.za
#PBS -r n
#PBS -o /mnt/lustre/users/student06/serial_out
#PBS -e /mnt/lustre/users/student06/serial_error

module purge
module load chpc/parallel_studio_xe/18.0.2/2018.2.046
source /apps/compilers/intel/parallel_studio_xe_2018_update2/compilers_and_libraries_2018.2.199/linux/mpi/intel64/bin/mpivars.sh

cd $PBS_O_WORKDIR
cp $PBS_NODEFILE hostfile

#icc -std=c99 -O2 serial.c -o serial

./serial -s 32 32
./serial -s 64 64
./serial -s 128 128
./serial -s 256 256
./serial -s 384 384
./serial -s 512 512
./serial -s 768 768
./serial -s 1024 1024
