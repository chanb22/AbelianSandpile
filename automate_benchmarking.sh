#!/bin/bash

num_iter=5
sizes=(32 64 128)
threads=(1 2 4 8)

serial_file="serial.csv"
omp_file="omp.csv"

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
        ./main -s "$size" "$size" >> "$size_serial_file"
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
    # Run for each num_threads, shown as rows (blank for serial because num_threads=1 always)
    for thread in "${threads[@]}"; do
        # Run for multiple iter, shown as columns, for average/median calc
        echo -n "$thread" >> "$size_omp_file"
        for ((i=1; i<$num_iter+1; i++)); do
            ./main-omp -s "$size" "$size" -t "$thread">> "$size_omp_file"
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
done

echo "Done"
