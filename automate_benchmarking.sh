#!/bin/bash

sizes=(32 64 128 256 512)
threads=(1 2 4 8 16 32 64)

# benchmark omp
echo "num_threads_used:,1,2,4,8,16,32,64" > omp.csv
for size in "${sizes[@]}"
do
    echo -n "for_size_" >> omp.csv && echo -n $size >> omp.csv && echo -n ':,' >> omp.csv
    for thread in "${threads[@]}"
    do
        ./main-omp -s $size $size -t $thread >> omp.csv && echo -n ',' >> omp.csv
    done
    head -c -1 omp.csv > temp.csv && mv temp.csv omp.csv
    echo "" >> omp.csv
done

echo "Done"
