#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define MAX_SIZE 100
#define PI 3.14159

// Global variables and arrays with explicit dimensions
int global_counter = 0;
float temperature_data[10];
char student_names[5][50];
double matrix[3][3];
int scores[MAX_SIZE];
const int xyz=100;

// Function prototypes to show parameters and return types
int calculate_sum(int a, int b, int c);
float compute_average(float values[], int count);
char* get_student_name(int index);
void display_results(int total, float avg, char* name);
double matrix_determinant(double mat[3][3]);

// Function implementations
int calculate_sum(int a, int b, int c) {
    int local_sum = a + b + c;
    global_counter++;
    
    // Function calls to other functions
    float avg = compute_average(temperature_data, 10);
    char* first_student = get_student_name(0);
    display_results(local_sum, avg, first_student);
    
    return local_sum;
}

float compute_average(float values[], int count) {
    float sum = 0.0;
    int i = 0;
    
    // Using global variables and arrays
    global_counter = global_counter + 1;
    
    for (i = 0; i < count; i++) {
        sum = sum + values[i];
        temperature_data[i] = values[i] * 1.5;
    }
    
    // Function calls to show inter-function dependencies
    int total = calculate_sum(10, 20, 30);
    
    return sum / count;
}

char* get_student_name(int index) {
    if (index >= 0 && index < 5) {
        // Working with multi-dimensional arrays
        strcpy(student_names[index], "John Doe");
        return student_names[index];
    }
    return "Unknown";
}

void display_results(int total, float avg, char* name) {
    // Multiple function calls to library functions
    printf("Total: %d\n", total);
    printf("Average: %.2f\n", avg);
    printf("Student: %s\n", name);
    
    // Using global arrays and variables
    scores[0] = total;
    global_counter = global_counter + 1;
    
    // More function calls
    double det = matrix_determinant(matrix);
    printf("Matrix determinant: %.2f\n", det);
}

double matrix_determinant(double mat[3][3]) {
    double det = 0.0;
    int i, j, k;
    
    // Initialize matrix with some values
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            matrix[i][j] = i + j + 1.0;
        }
    }
    
    // Simple determinant calculation (just for demonstration)
    det = mat[0][0] * (mat[1][1] * mat[2][2] - mat[1][2] * mat[2][1]);
    
    // Using more global variables
    global_counter++;
    temperature_data[0] = det;
    
    return det;
}

int main() {
    // Local variables with assignments
    int x = 15;
    int y = 25;
    int z = 35;
    float result_avg = 0.0;
    char buffer[256];
    double test_matrix[3][3];
    
    // Initialize arrays with values
    temperature_data[0] = 25.5;
    temperature_data[1] = 26.7;
    temperature_data[2] = 24.3;
    
    strcpy(student_names[0], "Alice Smith");
    strcpy(student_names[1], "Bob Johnson");
    
    // Function calls showing the call chain
    int sum_result = calculate_sum(x, y, z);
    result_avg = compute_average(temperature_data, 3);
    char* student = get_student_name(1);
    display_results(sum_result, result_avg, student);
    
    // More array usage
    for (int loop_var = 0; loop_var < 5; loop_var++) {
        scores[loop_var] = loop_var * 10;
        global_counter = global_counter + loop_var;
    }
    
    // Additional function calls
    double final_det = matrix_determinant(test_matrix);
    
    // Library function calls
    printf("Final counter value: %d\n", global_counter);
    printf("Final determinant: %.4f\n", final_det);
    
    // Memory functions to show more library calls
    int* dynamic_array = (int*)malloc(50 * sizeof(int));
    if (dynamic_array != NULL) {
        dynamic_array[0] = 100;
        printf("Dynamic array first element: %d\n", dynamic_array[0]);
        free(dynamic_array);
    }
    
    return 0;
}