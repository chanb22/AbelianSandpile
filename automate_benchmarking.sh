#!/bin/bash

num_iter=3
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
    echo "serial,0,1,2,3,4,5,6,7,8,9" > "$size_serial_file"
    # Run for each num_threads, shown as rows (blank for serial because num_threads=1 always)
    echo -n "0," >> "$size_serial_file"
    # Run for multiple iter, shown as columns, for average/median calc
    for ((i=0; i<"$num_iter"; i++)); do
        ./serial -s "$size" "$size" >> "$size_serial_file"
        echo -n ',' >> "$size_serial_file"
        # Print completion
        echo "Exp #""$i"": serial""_$size""_$size"
    done
    # Remove last comma from end of line
    sed -i '' -e '$ s/,$//' "$size_serial_file" >/dev/null 2>&1
    # Print completion
    echo "---"

    # --- Benchmark omp
    # Gen file name
    size_omp_file="$size"_"$omp_file"
    # Add file header
    echo "num_threads,0,1,2,3,4,5,6,7,8,9" > "$size_omp_file"
    # Run for each num_threads, shown as rows
    for thread in "${threads[@]}"; do
        # Run for multiple iter, shown as columns, for average/median calc
        echo -n "$thread", >> "$size_omp_file"
        for ((i=0; i<"$num_iter"; i++)); do
            ./omp -s "$size" "$size" -t "$thread">> "$size_omp_file"
            echo -n ',' >> "$size_omp_file"
            # Print completion
            echo "Exp #""$i"": omp""_$size""_$size""_$thread""_thread(s)"
        done
        # Remove last comma from end of line
        sed -i '' -e '$ s/,$//' "$size_omp_file" >/dev/null 2>&1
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
    echo "num_processes,0,1,2,3,4,5,6,7,8,9" > "$size_mpi_file"
    # Run for each num_processes, shown as rows
    for process in "${processes[@]}"; do
        # Run for multiple iter, shown as columns, for average/median calc
        echo -n "$process", >> "$size_mpi_file"
        for ((i=0; i<"$num_iter"; i++)); do
            mpirun -np "$process" ./mpi -s "$size" "$size" >> "$size_mpi_file"
            echo -n ',' >> "$size_mpi_file"
            # Print completion
            echo "Exp #""$i"": mpi""_$size""_$size""_$process""_process(es)"
        done
        # Remove last comma from end of line
        sed -i '' -e '$ s/,$//' "$size_mpi_file" >/dev/null 2>&1
        # Add new line
        echo "" >> "$size_mpi_file"
        # Print completion
        echo "---"
    done
    # Print completion
    echo "-------"
done

echo "Done"
