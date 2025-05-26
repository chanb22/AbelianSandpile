#include <stdio.h>
#include <stdlib.h>

void save_grid(const char *filename, const int width, const int height, int **grid) {
}

int main() {

    // Build grid
    const unsigned int width = 513;
    const unsigned int height = 513;

    // Allocate memory for array of arrays of ints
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

    // Simulate sand pile
    int is_stable = 0;
    while (!is_stable) {

        // Assume iteration is stable
        is_stable = 1;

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
        temp = old_grid;
        old_grid = new_grid;
        new_grid = temp;
    }

    // Swap old_grid and new_grid one last time for semantics
    temp = old_grid;
    old_grid = new_grid;
    new_grid = temp;

    // Save new_grid as image
    save_grid("output.ppm", width, height, new_grid);

    // Free the allocated memory
    for (int i = 0; i < height; i++) {
        free(old_grid[i]);
        free(new_grid[i]);
    }
    free(old_grid);
    free(new_grid);

    return 0;
}
