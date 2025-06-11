#!/bin/bash

num_iter=10
sizes=(32 64 128)
threads=(1 2 4 8)
processes=(1 2 4)

serial_file="serial.csv"
omp_file="omp.csv"
mpi_file="mpi.csv"

# Run for each size, shown as files
for size in "${sizes[@]}"; do

    # --- Benchmark single
    # Gen file name
    size_serial_file="$size"_"$serial_file"
    # Add file header
    echo "serial,1,2,3,4,5" > "$size_serial_file"
    # Run for each num_threads, shown as rows (blank for serial because num_threads=1 always)
    echo -n '' >> "$size_serial_file"
    # Run for multiple iter, shown as columns, for average/median calc
    for ((i=1; i<$num_iter+1; i++)); do
        ./serial -s "$size" "$size" >> "$size_serial_file"
        echo -n ',' >> "$size_serial_file"
        # Print completion
        echo "Exp #""$i"": serial""_$size""_$size"
    done
    # Remove last comma from end of line
    head -c -1 "$size_serial_file" > temp.csv && mv temp.csv "$size_serial_file"
    # Print completion
    echo "---"

    # --- Benchmark omp
    # Gen file name
    size_omp_file="$size"_"$omp_file"
    # Add file header
    echo "num_threads,1,2,3,4,5" > "$size_omp_file"
    # Run for each num_threads, shown as rows
    for thread in "${threads[@]}"; do
        # Run for multiple iter, shown as columns, for average/median calc
        echo -n "$thread" >> "$size_omp_file"
        for ((i=1; i<$num_iter+1; i++)); do
            ./omp -s "$size" "$size" -t "$thread">> "$size_omp_file"
            echo -n ',' >> "$size_omp_file"
            # Print completion
            echo "Exp #""$i"": serial""_$size""_$size""_$thread""_thread(s)"
        done
        # Remove last comma from end of line
        head -c -1 "$size_omp_file" > temp.csv && mv temp.csv "$size_omp_file"
        # Add new line
        echo "" >> "$size_omp_file"
        # Print completion
        echo "---"
    done
    # Print completion
    echo "-------"

    # --- Benchmark mpi
    # Gen file name
    size_mpi_file="$size"_"$mpi_file"
    # Add file header
    echo "num_processes,1,2,3,4,5" > "$size_mpi_file"
    # Run for each num_processes, shown as rows
    for process in "${processes[@]}"; do
        # Run for multiple iter, shown as columns, for average/median calc
        echo -n "$process" >> "$size_mpi_file"
        for ((i=1; i<$num_iter+1; i++)); do
            mpirun -np "$process" ./mpi -s "$size" "$size" >> "$size_mpi_file"
            echo -n ',' >> "$size_mpi_file"
            # Print completion
            echo "Exp #""$i"": mpi""_$size""_$size""_$process""_process(es)"
        done
        # Remove last comma from end of line
        head -c -1 "$size_mpi_file" > temp.csv && mv temp.csv "$size_mpi_file"
        # Add new line
        echo "" >> "$size_mpi_file"
        # Print completion
        echo "---"
    done
    # Print completion
    echo "-------"
done

echo "Done"
