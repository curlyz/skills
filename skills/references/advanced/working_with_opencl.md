# Working with OpenCL in MQL5

MQL5 provides OpenCL integration for GPU-accelerated computing, enabling massive parallel processing for mathematical calculations and trading algorithms.

## Overview

OpenCL (Open Computing Language) in MQL5:
- **GPU acceleration** - Offload computations to GPU
- **Parallel processing** - Execute thousands of threads simultaneously
- **High performance** - 10-100x speedup for suitable algorithms
- **Cross-platform** - Works with AMD, NVIDIA, Intel GPUs

**Use cases:**
- Matrix operations
- Genetic algorithms
- Neural networks
- Monte Carlo simulations
- Pattern recognition
- Complex mathematical calculations

## System Requirements

### Hardware Check

```mql5
// Check OpenCL availability
void CheckOpenCLDevices() {
    int total = OpenCLGetDeviceTotalCount(OPENCL_DEVICE_TYPE_ALL);

    Print("Total OpenCL devices: ", total);

    for(int i = 0; i < total; i++) {
        string name, vendor, version;
        OpenCLGetDeviceInfo(i, OPENCL_DEVICE_NAME, name);
        OpenCLGetDeviceInfo(i, OPENCL_DEVICE_VENDOR, vendor);
        OpenCLGetDeviceInfo(i, OPENCL_DEVICE_VERSION, version);

        ulong maxMem, maxAlloc;
        OpenCLGetDeviceInfo(i, OPENCL_DEVICE_MAX_MEM_ALLOC_SIZE, maxAlloc);
        OpenCLGetDeviceInfo(i, OPENCL_DEVICE_GLOBAL_MEM_SIZE, maxMem);

        int computeUnits, frequency;
        OpenCLGetDeviceInfo(i, OPENCL_DEVICE_MAX_COMPUTE_UNITS, computeUnits);
        OpenCLGetDeviceInfo(i, OPENCL_DEVICE_MAX_CLOCK_FREQUENCY, frequency);

        Print("Device ", i, ": ", name);
        Print("  Vendor: ", vendor);
        Print("  Version: ", version);
        Print("  Compute Units: ", computeUnits);
        Print("  Frequency: ", frequency, " MHz");
        Print("  Global Memory: ", maxMem / 1024 / 1024, " MB");
        Print("  Max Allocation: ", maxAlloc / 1024 / 1024, " MB");
    }
}
```

## Basic OpenCL Program

### Kernel Code (OpenCL C)

```c
// simple_kernel.cl
__kernel void vectorAdd(__global const float* a,
                       __global const float* b,
                       __global float* c,
                       const int n) {
    int i = get_global_id(0);
    if(i < n) {
        c[i] = a[i] + b[i];
    }
}

__kernel void multiplyByScalar(__global float* data,
                               const float scalar,
                               const int n) {
    int i = get_global_id(0);
    if(i < n) {
        data[i] *= scalar;
    }
}

__kernel void calculateSMA(__global const double* prices,
                          __global double* sma,
                          const int period,
                          const int total) {
    int i = get_global_id(0);
    if(i >= period - 1 && i < total) {
        double sum = 0;
        for(int j = 0; j < period; j++) {
            sum += prices[i - j];
        }
        sma[i] = sum / period;
    }
}
```

### MQL5 OpenCL Integration

```mql5
#include <Math/Stat/Stat.mqh>

// OpenCL handles
int clContext;
int clProgram;
int clKernel;
int clQueue;

//+------------------------------------------------------------------+
//| Initialize OpenCL                                                 |
//+------------------------------------------------------------------+
bool InitOpenCL() {
    // Select device (GPU)
    int device = OpenCLGetDeviceTotalCount(OPENCL_DEVICE_TYPE_GPU);
    if(device == 0) {
        Print("No GPU devices found");
        return false;
    }

    Print("Using GPU device 0");

    // Create context
    clContext = OpenCLCreateContext(device);
    if(clContext == 0) {
        Print("Failed to create context");
        return false;
    }

    // Create program from kernel file
    clProgram = OpenCLCreateProgram(clContext, "simple_kernel.cl");
    if(clProgram == 0) {
        Print("Failed to create program");
        OpenCLReleaseContext(clContext);
        return false;
    }

    // Create kernel
    clKernel = OpenCLCreateKernel(clProgram, "vectorAdd");
    if(clKernel == 0) {
        Print("Failed to create kernel");
        OpenCLReleaseProgram(clProgram);
        OpenCLReleaseContext(clContext);
        return false;
    }

    // Create command queue
    clQueue = OpenCLCreateCommandQueue(clContext, device);
    if(clQueue == 0) {
        Print("Failed to create command queue");
        OpenCLReleaseKernel(clKernel);
        OpenCLReleaseProgram(clProgram);
        OpenCLReleaseContext(clContext);
        return false;
    }

    Print("OpenCL initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Execute vector addition on GPU                                    |
//+------------------------------------------------------------------+
void GPUVectorAdd() {
    const int n = 1000000;
    float a[], b[], c[];
    ArrayResize(a, n);
    ArrayResize(b, n);
    ArrayResize(c, n);

    // Initialize data
    for(int i = 0; i < n; i++) {
        a[i] = (float)i;
        b[i] = (float)(i * 2);
    }

    // Create buffers
    int bufA = OpenCLCreateBuffer(clContext, CL_MEM_READ_ONLY, n * sizeof(float));
    int bufB = OpenCLCreateBuffer(clContext, CL_MEM_READ_ONLY, n * sizeof(float));
    int bufC = OpenCLCreateBuffer(clContext, CL_MEM_WRITE_ONLY, n * sizeof(float));

    // Write data to GPU
    OpenCLWriteBuffer(clQueue, bufA, 0, a, 0, n, 0);
    OpenCLWriteBuffer(clQueue, bufB, 0, b, 0, n, 0);

    // Set kernel arguments
    OpenCLSetKernelArg(clKernel, 0, sizeof(int), bufA);
    OpenCLSetKernelArg(clKernel, 1, sizeof(int), bufB);
    OpenCLSetKernelArg(clKernel, 2, sizeof(int), bufC);
    OpenCLSetKernelArgMem(clKernel, 3, sizeof(int), n);

    // Execute kernel
    uint workSize = n;
    OpenCLExecute(clQueue, clKernel, 1, &workSize, &workSize);

    // Read results
    OpenCLReadBuffer(clQueue, bufC, 0, c, 0, n, 0);

    // Verify
    bool correct = true;
    for(int i = 0; i < n; i++) {
        if(c[i] != a[i] + b[i]) {
            correct = false;
            break;
        }
    }
    Print("GPU calculation ", correct ? "correct" : "incorrect");

    // Cleanup
    OpenCLReleaseBuffer(bufA);
    OpenCLReleaseBuffer(bufB);
    OpenCLReleaseBuffer(bufC);
}

//+------------------------------------------------------------------+
//| Cleanup OpenCL                                                    |
//+------------------------------------------------------------------+
void CleanupOpenCL() {
    if(clQueue != 0) OpenCLReleaseCommandQueue(clQueue);
    if(clKernel != 0) OpenCLReleaseKernel(clKernel);
    if(clProgram != 0) OpenCLReleaseProgram(clProgram);
    if(clContext != 0) OpenCLReleaseContext(clContext);
}

int OnInit() {
    if(!InitOpenCL()) return INIT_FAILED;
    GPUVectorAdd();
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    CleanupOpenCL();
}
```

## Practical Examples

### Moving Average Calculation

```mql5
// OpenCL kernel
// __kernel void calculateSMA(...)

// MQL5 wrapper
void CalculateSMA_GPU(double &prices[], double &sma[], int period) {
    int n = ArraySize(prices);
    ArrayResize(sma, n);
    ArrayInitialize(sma, 0);

    // Create buffers
    int bufPrices = OpenCLCreateBuffer(clContext, CL_MEM_READ_ONLY, n * sizeof(double));
    int bufSMA = OpenCLCreateBuffer(clContext, CL_MEM_WRITE_ONLY, n * sizeof(double));

    // Copy prices to GPU
    OpenCLWriteBuffer(clQueue, bufPrices, 0, prices, 0, n, 0);

    // Create kernel
    int kernel = OpenCLCreateKernel(clProgram, "calculateSMA");

    // Set arguments
    OpenCLSetKernelArgMem(kernel, 0, bufPrices);
    OpenCLSetKernelArgMem(kernel, 1, bufSMA);
    OpenCLSetKernelArg(kernel, 2, sizeof(int), period);
    OpenCLSetKernelArg(kernel, 3, sizeof(int), n);

    // Execute
    uint workSize = n;
    OpenCLExecute(clQueue, kernel, 1, &workSize, &workSize);

    // Read results
    OpenCLReadBuffer(clQueue, bufSMA, 0, sma, 0, n, 0);

    // Cleanup
    OpenCLReleaseKernel(kernel);
    OpenCLReleaseBuffer(bufPrices);
    OpenCLReleaseBuffer(bufSMA);
}
```

### Matrix Multiplication

```c
// OpenCL kernel for matrix multiplication
__kernel void matrixMultiply(__global const double* A,
                           __global const double* B,
                           __global double* C,
                           const int N,
                           const int M,
                           const int P) {
    int row = get_global_id(0);
    int col = get_global_id(1);

    if(row < N && col < P) {
        double sum = 0.0;
        for(int k = 0; k < M; k++) {
            sum += A[row * M + k] * B[k * P + col];
        }
        C[row * P + col] = sum;
    }
}
```

```mql5
// MQL5 matrix multiplication
void MatrixMultiply_GPU(double &A[], double &B[], double &C[], int N, int M, int P) {
    // Create buffers
    int bufA = OpenCLCreateBuffer(clContext, CL_MEM_READ_ONLY, N * M * sizeof(double));
    int bufB = OpenCLCreateBuffer(clContext, CL_MEM_READ_ONLY, M * P * sizeof(double));
    int bufC = OpenCLCreateBuffer(clContext, CL_MEM_WRITE_ONLY, N * P * sizeof(double));

    // Copy matrices to GPU
    OpenCLWriteBuffer(clQueue, bufA, 0, A, 0, N * M, 0);
    OpenCLWriteBuffer(clQueue, bufB, 0, B, 0, M * P, 0);

    // Create kernel
    int kernel = OpenCLCreateKernel(clProgram, "matrixMultiply");

    // Set arguments
    OpenCLSetKernelArgMem(kernel, 0, bufA);
    OpenCLSetKernelArgMem(kernel, 1, bufB);
    OpenCLSetKernelArgMem(kernel, 2, bufC);
    OpenCLSetKernelArg(kernel, 3, sizeof(int), N);
    OpenCLSetKernelArg(kernel, 4, sizeof(int), M);
    OpenCLSetKernelArg(kernel, 5, sizeof(int), P);

    // Execute (2D work size)
    uint globalWorkSize[2] = {N, P};
    OpenCLExecute(clQueue, kernel, 2, globalWorkSize, globalWorkSize);

    // Read results
    OpenCLReadBuffer(clQueue, bufC, 0, C, 0, N * P, 0);

    // Cleanup
    OpenCLReleaseKernel(kernel);
    OpenCLReleaseBuffer(bufA);
    OpenCLReleaseBuffer(bufB);
    OpenCLReleaseBuffer(bufC);
}
```

### Monte Carlo Simulation

```c
// OpenCL Monte Carlo kernel
__kernel void monteCarlo(__global double* results,
                       const double S,
                       const double K,
                       const double T,
                       const double r,
                       const double sigma,
                       const uint seed) {
    int i = get_global_id(0);

    // Random number generation (simple)
    uint local_seed = seed + i;
    double sum = 0.0;

    const int PATHS = 10000;
    for(int j = 0; j < PATHS; j++) {
        // Box-Muller transform for normal distribution
        double u1 = (local_seed = local_seed * 1103515245 + 12345) / (double)UINT_MAX;
        double u2 = (local_seed = local_seed * 1103515245 + 12345) / (double)UINT_MAX;
        double z = sqrt(-2.0 * log(u1)) * cos(2.0 * M_PI * u2);

        // Stock price at maturity
        double ST = S * exp((r - 0.5 * sigma * sigma) * T + sigma * sqrt(T) * z);

        // Payoff
        sum += fmax(ST - K, 0.0);
    }

    results[i] = sum / PATHS * exp(-r * T);
}
```

## Performance Tips

### 1. Optimize Memory Transfer

```mql5
// Bad: Multiple small transfers
for(int i = 0; i < 100; i++) {
    OpenCLWriteBuffer(clQueue, buffer, i * size, data, i * size, size, 0);
}

// Good: Single bulk transfer
OpenCLWriteBuffer(clQueue, buffer, 0, data, 0, totalSize, 0);
```

### 2. Use Appropriate Work Group Sizes

```mql5
// Query device for optimal work group size
size_t maxWorkGroupSize;
OpenCLGetDeviceInfo(device, OPENCL_DEVICE_MAX_WORK_GROUP_SIZE, maxWorkGroupSize);

// Use multiple of warp size (32 for NVIDIA)
size_t workSize = ((n + 31) / 32) * 32;
```

### 3. Minimize Kernel Launches

```mql5
// Bad: Separate kernel for each operation
for(int i = 0; i < 100; i++) {
    OpenCLExecute(clQueue, kernel, ...);
}

// Good: Single kernel processing all data
uint globalSize = totalData;
OpenCLExecute(clQueue, kernel, 1, &globalSize, &globalSize);
```

## Complete Example: Neural Network Inference

```mql5
//+------------------------------------------------------------------+
//| GPU-Accelerated Neural Network                                     |
//+------------------------------------------------------------------+
#property strict

int clContext, clProgram, clQueue;
int kernelForward;

bool InitOpenCLNN() {
    int device = OpenCLGetDeviceTotalCount(OPENCL_DEVICE_TYPE_GPU);
    if(device == 0) return false;

    clContext = OpenCLCreateContext(0);
    clProgram = OpenCLCreateProgram(clContext, "neural_network.cl");
    clQueue = OpenCLCreateCommandQueue(clContext, 0);

    kernelForward = OpenCLCreateKernel(clProgram, "forwardPass");

    return (clContext != 0 && clProgram != 0 && clQueue != 0 && kernelForward != 0);
}

void ForwardPass_GPU(double &inputs[], double &weights[], double &outputs[]) {
    int inputSize = ArraySize(inputs);
    int outputSize = ArraySize(outputs);

    // Create buffers
    int bufIn = OpenCLCreateBuffer(clContext, CL_MEM_READ_ONLY, inputSize * sizeof(double));
    int bufWeights = OpenCLCreateBuffer(clContext, CL_MEM_READ_ONLY,
                                       inputSize * outputSize * sizeof(double));
    int bufOut = OpenCLCreateBuffer(clContext, CL_MEM_WRITE_ONLY, outputSize * sizeof(double));

    // Transfer data
    OpenCLWriteBuffer(clQueue, bufIn, 0, inputs, 0, inputSize, 0);
    OpenCLWriteBuffer(clQueue, bufWeights, 0, weights, 0, inputSize * outputSize, 0);

    // Set kernel args
    OpenCLSetKernelArgMem(kernelForward, 0, bufIn);
    OpenCLSetKernelArgMem(kernelForward, 1, bufWeights);
    OpenCLSetKernelArgMem(kernelForward, 2, bufOut);
    OpenCLSetKernelArg(kernelForward, 3, sizeof(int), inputSize);
    OpenCLSetKernelArg(kernelForward, 4, sizeof(int), outputSize);

    // Execute
    uint workSize = outputSize;
    OpenCLExecute(clQueue, kernelForward, 1, &workSize, &workSize);

    // Read results
    OpenCLReadBuffer(clQueue, bufOut, 0, outputs, 0, outputSize, 0);

    // Cleanup
    OpenCLReleaseBuffer(bufIn);
    OpenCLReleaseBuffer(bufWeights);
    OpenCLReleaseBuffer(bufOut);
}
```

## Debugging OpenCL

```mql5
// Error checking macro
#define CHECK_OPENCL_ERROR(call) \
    do { \
        int result = call; \
        if(result == 0) { \
            Print("OpenCL error at line ", __LINE__, ": ", #call); \
            return false; \
        } \
    } while(0)

// Usage
bool SafeOpenCLOperation() {
    CHECK_OPENCL_ERROR(clContext = OpenCLCreateContext(0));
    CHECK_OPENCL_ERROR(clProgram = OpenCLCreateProgram(clContext, "kernel.cl"));
    CHECK_OPENCL_ERROR(clKernel = OpenCLCreateKernel(clProgram, "process"));
    return true;
}
```

## Best Practices

1. **Validate device** - Check if GPU is available
2. **Profile first** - Test if GPU actually improves performance
3. **Batch operations** - Minimize CPU-GPU transfers
4. **Use local memory** - Leverage GPU shared memory
5. **Handle errors** - Check return values
6. **Clean up resources** - Release buffers and kernels

## When NOT to Use OpenCL

- **Small datasets** - Overhead outweighs benefits
- **Sequential algorithms** - Can't be parallelized
- **Frequent synchronization** - Too much CPU-GPU communication
- **Simple calculations** - CPU is fast enough

## See Also

- [DirectX](working_with_directx.md) - GPU graphics
- [Mathematics](mathematics.md) - Mathematical functions
- [ONNX Models](onnx_models.md) - Machine learning models
