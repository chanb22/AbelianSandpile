#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <mpi.h>

#define INDEX(y, x) ((y) * width + (x))

void save_grid(const char *filename, const int width, const int height, int *grid) {

    // Open file
    FILE *fp = fopen(filename, "wb");
    if (!fp) {
        perror("Failed to open file");
        exit(1);
    }

    // Write PPM header (binary P6 format)
    fprintf(fp, "P6\n%d %d\n255\n", width, height);

    // Build image based on grid data
    unsigned char *img = malloc(width * height * 3);
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {

            int idx = (y * width + x) * 3;
            img[idx + 0] = 0; // Red
            img[idx + 1] = 0; // Green
            img[idx + 2] = 0; // Blue

            switch (grid[INDEX(y, x)]) {
            case 0:
                // Black
                break;
            case 1:
                img[idx + 1] = 255; // Green
                break;
            case 2:
                img[idx + 2] = 255; // Blue
                break;
            case 3:
                img[idx + 0] = 255; // Red
                break;
            default:
                // White to indicate error
                img[idx + 0] = 255;
                img[idx + 1] = 255;
                img[idx + 2] = 255;
                break;
            }
        }
    }

    // Write image data
    fwrite(img, 3, width * height, fp);

    // Cleanup
    free(img);
    fclose(fp);
}

int main(int argc, char *argv[]) {

    // Init cmd args
    unsigned int width = 0;
    unsigned int height = 0;

    // Get cmd args
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-s") == 0) {
            if (i + 2 < argc) {
                width = atoi(argv[i + 1]);
                height = atoi(argv[i + 2]);
                i += 2;
            } else {
                printf("Error: -s flag requires two numeric arguments\n");
                return 1;
            }
        } else {
            printf("Error: Invalid arguments\n");
            return 1;
        }
    }

    MPI_Init(&argc, &argv);

    int rank, size;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    int num_rows = height / size;
    int remainder = height % size;
    int start_row_offset = remainder;
    int end_row_offset = 0;
    if (rank < remainder) {
        start_row_offset = rank;
        end_row_offset = 1;
    }
    int start_row = rank * num_rows + start_row_offset;
    int end_row = start_row + num_rows + end_row_offset;

    // Allocate memory for grids (1D/flat arrays for ease of use with MPI)
    int *old_grid = malloc(height * width * sizeof(int));
    int *new_grid = calloc(height * width, sizeof(int)); // calloc initializes grid to all 0;
    int *temp;

    // Calculate parameters for Gatherv to combine grids for final grid at the end
    int *recvcounts = malloc(size * sizeof(int));
    int *displs = malloc(size * sizeof(int));
    int offset = 0;
    for (int i = 0; i < size; i++) {
        int rows_offset = 0;
        if (i < remainder) {
            rows_offset = 1;
        }
        int rows = num_rows + rows_offset;
        recvcounts[i] = rows * width;
        displs[i] = offset;
        offset += recvcounts[i];
    }

    // Init old_grid
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
            old_grid[INDEX(y, x)] = 4;
        }
    }

    MPI_Barrier(MPI_COMM_WORLD);
    double start;
    // Start benchmarking timer on master process only
    if (rank == 0) {
        start = MPI_Wtime();
    }

    // Simulate sand pile
    int is_stable = 0;
    while (!is_stable) {

        // Assume iteration is stable
        int local_is_stable = 1;

        // Process iteration and update stability
        for (int y = start_row; y < end_row; y++) {
            //break;
            for (int x = 0; x < width; x++) {

                // Update self
                new_grid[INDEX(y, x)] = old_grid[INDEX(y, x)] % 4;

                // Update right neighbour
                if (x + 1 < width) {
                    new_grid[INDEX(y, x)] += old_grid[INDEX(y, x + 1)] / 4;
                }
                // Update left neighbour
                if (x - 1 > 0) {
                    new_grid[INDEX(y, x)] += old_grid[INDEX(y, x - 1)] / 4;
                }
                // Update below neighbour
                if (y + 1 < height) {
                    new_grid[INDEX(y, x)] += old_grid[INDEX(y + 1, x)] / 4;
                }
                // Update above neighbour
                if (y - 1 > 0) {
                    new_grid[INDEX(y, x)] += old_grid[INDEX(y - 1, x)] / 4;
                }

                // Check if stable
                if (new_grid[INDEX(y, x)] != old_grid[INDEX(y, x)]) {
                    local_is_stable = 0;
                }
            }
        }

        if (rank > 0) {
            MPI_Sendrecv(&new_grid[start_row * width], width, MPI_INT, rank - 1, 0,
                         &new_grid[(start_row - 1) * width], width, MPI_INT, rank - 1, 1, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
        }
        if (rank < (size - 1)) {
            MPI_Sendrecv(&new_grid[(end_row - 1) * width], width, MPI_INT, rank + 1, 1,
                         &new_grid[end_row * width], width, MPI_INT, rank + 1, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
        }

        // Check if all processes are stable by reduction
        MPI_Allreduce(&local_is_stable, &is_stable, 1, MPI_INT, MPI_LAND, MPI_COMM_WORLD);

        // Swap old_grid and new_grid
        // old_grid should be new_grid for next iteration
        // new_grid can be any garbage date since it will be immediately overwritten
        // (in practice we let the garbage data be old_grid)
        temp = old_grid;
        old_grid = new_grid;
        new_grid = temp;
    }

    // Swap old_grid and new_grid one last time for semantics
    temp = old_grid;
    old_grid = new_grid;
    new_grid = temp;

    MPI_Gatherv(&new_grid[start_row * width], (end_row - start_row) * width, MPI_INT,
                new_grid, recvcounts, displs, MPI_INT, 0, MPI_COMM_WORLD);

    MPI_Barrier(MPI_COMM_WORLD);
    // End benchmarking timer
    double end;
    double time_spent;
    if (rank == 0) {
        end = MPI_Wtime();
        time_spent = (double)(end - start);

        // Save new_grid as image
        char filename[50];
        sprintf(filename, "mpi_%d_%d.ppm", width, height);
        save_grid(filename, width, height, new_grid);
    }

    free(old_grid);
    free(new_grid);
    free(recvcounts);
    free(displs);

    MPI_Finalize();

    // Print simulation execution time in seconds
    if (rank == 0) {
        printf("%f\n", time_spent);
    }

    return 0;
}
