#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <omp.h>

void save_grid(const char *filename, const int width, const int height, int **grid) {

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

            switch (grid[y][x]) {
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
    unsigned int num_cores = 1;
    unsigned int num_nodes = 1;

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
        } else if (strcmp(argv[i], "-c") == 0) {
            if (i + 1 < argc) {
                num_cores = atoi(argv[i + 1]);
                i += 1;
            } else {
                printf("Error: -c flag requires one numeric argument\n");
                return 1;
            }
        } else if (strcmp(argv[i], "-n") == 0) {
            if (i + 1 < argc) {
                num_nodes = atoi(argv[i + 1]);
                i += 1;
            } else {
                printf("Error: -n flag requires one numeric argument\n");
                return 1;
            }
        } else {
            printf("Error: Invalid arguments\n");
            return 1;
        }
    }

    // Allocate memory for grids
    int **old_grid = malloc(height * sizeof(int *));
    int **new_grid = malloc(height * sizeof(int *));
    for (int i = 0; i < height; i++) {
        old_grid[i] = malloc(width * sizeof(int));
        new_grid[i] = malloc(width * sizeof(int));
    }
    int **temp;

    // Init old_grid
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
            old_grid[y][x] = 4;
        }
    }

    // Start benchmarking timer
    //clock_t start = clock();
    double start = omp_get_wtime();

    // Simulate sand pile
    int is_stable = 0;
    #pragma omp parallel
    {
        while (!is_stable) {
            // Assume iteration is stable
            #pragma omp barrier
            
            #pragma omp single
            {
                is_stable = 1;
            }

            #pragma omp for reduction(&&: is_stable)
            // Process iteration and update stability
            for (int y = 0; y < height; y++) {
                for (int x = 0; x < width; x++) {
                    // Update self
                    new_grid[y][x] = old_grid[y][x] % 4;

                    // Update right neighbour
                    if (x + 1 < width) {
                        new_grid[y][x] += old_grid[y][x + 1] / 4;
                    }
                    // Update left neighbour
                    if (x - 1 > 0) {
                        new_grid[y][x] += old_grid[y][x - 1] / 4;
                    }
                    // Update below neighbour
                    if (y + 1 < height) {
                        new_grid[y][x] += old_grid[y + 1][x] / 4;
                    }
                    // Update above neighbour
                    if (y - 1 > 0) {
                        new_grid[y][x] += old_grid[y - 1][x] / 4;
                    }

                    // Check if stable
                    if (new_grid[y][x] != old_grid[y][x]) {
                        is_stable = 0;
                    }
                }
            }

            // Swap old_grid and new_grid
            // old_grid should be new_grid for next iteration
            // new_grid can be any garbage date since it will be immediately overwritten
            // (in practice we let the garbage data be old_grid)
            #pragma omp single
            {
                temp = old_grid;
                old_grid = new_grid;
                new_grid = temp;
            }
        }
    }

    // End benchmarking timer
    //clock_t end = clock();
    double end = omp_get_wtime();
    //double time_spent = (double)(end - start) / CLOCKS_PER_SEC;
    double time_spent = (double)(end - start);

    // Swap old_grid and new_grid one last time for semantics
    temp = old_grid;
    old_grid = new_grid;
    new_grid = temp;

    // Save new_grid as image
    char filename[50];
    sprintf(filename, "omp_%d_%d_%d_cores_%d_nodes.ppm", width, height, num_cores, num_nodes);
    save_grid(filename, width, height, new_grid);

    // Free the allocated memory
    for (int i = 0; i < height; i++) {
        free(old_grid[i]);
        free(new_grid[i]);
    }
    free(old_grid);
    free(new_grid);

    // Print simulation execution time
    printf("Execution time: %f seconds\n", time_spent);

    return 0;
}
