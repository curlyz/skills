# Working with OpenCL

---
title: Working with OpenCL
source: https://www.mql5.com/en/docs/opencl
fetched: 2026-02-01
category: Advanced
---

# Working with OpenCL

**URL**: https://www.mql5.com/en/docs/opencl
**Last Updated**: 2026-02-01

## Table of Contents
- [Overview](#overview)
- [System Requirements](#system-requirements)
- [Setup and Configuration](#setup-and-configuration)
- [Double Type Support](#double-type-support)
- [Source Code Organization](#source-code-organization)
- [Error Handling](#error-handling)
- [Complete Example](#complete-example)
- [Performance Optimization](#performance-optimization)
- [Available Functions](#available-functions)
- [Troubleshooting](#troubleshooting)
- [Best Practices](#best-practices)
- [See Also](#see-also)

## Overview

OpenCL (Open Computing Language) enables parallel computing on GPUs, CPUs, and other processors. MQL5 provides native OpenCL support for accelerating computational tasks, particularly beneficial for:

- Matrix and vector operations
- Technical indicator calculations
- Machine learning preprocessing
- Optimization algorithms
- Statistical computations

Modern video cards contain hundreds of small specialized processors that can simultaneously perform simple mathematical operations with incoming data streams. The OpenCL language organizes parallel computing and provides greater speed for a certain class of tasks.

## System Requirements

### Hardware Requirements
- **GPU**: Video card supporting OpenCL 1.1 or higher
- **Compute Capability**: GPU with parallel processing cores
- **Memory**: Sufficient GPU memory for data buffers

### Software Requirements
- **Graphics Drivers**: Latest drivers with OpenCL support
- **Operating System**: Windows 7 or later (for MetaTrader 5)
- **Platform**: MetaTrader 5 terminal build 2495 or higher

### Checking OpenCL Support

```mql5
// Check if OpenCL is available
int device_count = (int)CLGetInfoInteger(0, CL_DEVICE_COUNT);
if(device_count <= 0)
{
    Print("No OpenCL devices found");
    return;
}

Print("OpenCL devices available: ", device_count);
```

## Setup and Configuration

### Step 1: Verify OpenCL Installation

```mql5
// Get OpenCL platform information
string platform_name;
if(CLGetInfoString(0, CL_PLATFORM_NAME, platform_name))
{
    Print("OpenCL Platform: ", platform_name);
}

// Get device information
string device_name;
if(CLGetInfoString(0, CL_DEVICE_NAME, device_name))
{
    Print("OpenCL Device: ", device_name);
}

long max_compute_units = CLGetInfoInteger(0, CL_DEVICE_MAX_COMPUTE_UNITS);
Print("Max Compute Units: ", max_compute_units);
```

### Step 2: Create OpenCL Context

```mql5
int context = CLContextCreate(0);
if(context == INVALID_HANDLE)
{
    Print("Failed to create OpenCL context");
    int error = (int)CLGetInfoInteger(0, CL_LAST_ERROR);
    Print("Error code: ", error);
    return;
}
Print("OpenCL context created successfully");
```

## Double Type Support

In some graphic cards working with the double type numbers is disabled by default. This can lead to compilation error 5105. To enable support for the double type numbers, please add the following directive to your OpenCL program:

```opencl
#pragma OPENCL EXTENSION cl_khr_fp64 : enable
```

However if a graphic card doesn't support double, enabling this directive won't be of help.

**Checking Double Support:**

```mql5
// Check if device supports double precision
string device_extensions;
CLGetInfoString(0, CL_DEVICE_EXTENSIONS, device_extensions);

if(StringFind(device_extensions, "cl_khr_fp64") >= 0)
    Print("Double precision supported");
else
    Print("Double precision NOT supported");
```

## Source Code Organization

It is recommended to write the source code for OpenCL in separate CL files, which can later be included in the MQL5 program using the resource variables.

### Directory Structure
```
MQL5/Experts/
├── MyExpert.mq5
└── OpenCL/
    └── vector_add.cl
```

### Including OpenCL Code as Resource

**In MyExpert.mq5:**
```mql5
#resource "OpenCL/vector_add.cl" as string cl_kernel_code

int OnInit()
{
    // Create program from resource
    int program = CLProgramCreate(context, cl_kernel_code);
    // ...
}
```

**OpenCL/vector_add.cl:**
```opencl
#pragma OPENCL EXTENSION cl_khr_fp64 : enable

__kernel void vector_add(__global const double *a,
                        __global const double *b,
                        __global double *c,
                        const int size)
{
    int i = get_global_id(0);
    if(i < size)
        c[i] = a[i] + b[i];
}
```

## Error Handling

To get information about the last error in an OpenCL program, use the CLGetInfoInteger and CLGetInfoString functions that allow getting the error code and text description.

### Getting the Last Error Code

To get the latest OpenCL error, call CLGetInfoInteger, while the handle parameter is ignored (can be set to zero).

**Description of errors**: https://registry.khronos.org/OpenCL/specs/3.0-unified/html/OpenCL_API.html#CL_SUCCESS

**Example**:
```mql5
//--- the first 'handle' parameter is ignored when getting the last error code
int code = (int)CLGetInfoInteger(0, CL_LAST_ERROR);
```

### Getting Error Text Description

For an unknown error code, the "unknown OpenCL error N" string is returned where N is an error code.

**Example**:
```mql5
//--- get the code of the last OpenCL error
int   code = (int)CLGetInfoInteger(0, CL_LAST_ERROR);
string desc; // to get an error text description

//--- use the error code to get an error text description
if(!CLGetInfoString(code, CL_ERROR_DESCRIPTION, desc))
  desc = "cannot get OpenCL error description, " + (string)GetLastError();
Print(desc);

//--- in order to get the description of the last OpenCL error without getting the code first,
//--- pass CL_LAST_ERROR
if(!CLGetInfoString(CL_LAST_ERROR, CL_ERROR_DESCRIPTION, desc))
  desc = "cannot get OpenCL error description, " + (string)GetLastError();
Print(desc);
```

### Comprehensive Error Handling Function

```mql5
bool CheckOpenCLError(const string operation)
{
    int error = (int)CLGetInfoInteger(0, CL_LAST_ERROR);
    if(error != CL_SUCCESS)
    {
        string error_desc;
        if(!CLGetInfoString(error, CL_ERROR_DESCRIPTION, error_desc))
            error_desc = "Unknown error";

        Print("OpenCL Error in '", operation, "': ");
        Print("  Code: ", error, " - ", error_desc);
        return false;
    }
    return true;
}
```

## Complete Example

### Vector Addition using OpenCL

**MQL5 Code:**
```mql5
#resource "OpenCL/vector_add.cl" as string cl_kernel_code

#property strict

input int vector_size = 1000000;

int context;
int program;
int kernel;
int buffer_a;
int buffer_b;
int buffer_c;

int OnInit()
{
    // Create OpenCL context
    context = CLContextCreate(0);
    if(context == INVALID_HANDLE)
    {
        Print("Failed to create OpenCL context");
        return INIT_FAILED;
    }

    // Create program from source
    program = CLProgramCreate(context, cl_kernel_code);
    if(program == INVALID_HANDLE)
    {
        Print("Failed to create OpenCL program");
        CheckOpenCLError("CLProgramCreate");
        return INIT_FAILED;
    }

    // Create kernel
    kernel = CLKernelCreate(program, "vector_add");
    if(kernel == INVALID_HANDLE)
    {
        Print("Failed to create OpenCL kernel");
        CheckOpenCLError("CLKernelCreate");
        return INIT_FAILED;
    }

    // Prepare data
    double array_a[];
    double array_b[];
    double array_c[];
    ArrayResize(array_a, vector_size);
    ArrayResize(array_b, vector_size);
    ArrayResize(array_c, vector_size);

    // Initialize data
    for(int i = 0; i < vector_size; i++)
    {
        array_a[i] = (double)i;
        array_b[i] = (double)i * 2.0;
    }

    // Create buffers
    buffer_a = CLBufferCreate(context, vector_size * sizeof(double),
                               CL_MEM_READ_ONLY);
    buffer_b = CLBufferCreate(context, vector_size * sizeof(double),
                               CL_MEM_READ_ONLY);
    buffer_c = CLBufferCreate(context, vector_size * sizeof(double),
                               CL_MEM_WRITE_ONLY);

    // Write data to buffers
    CLBufferWrite(context, buffer_a, array_a);
    CLBufferWrite(context, buffer_b, array_b);

    // Set kernel arguments
    CLSetKernelArgMem(kernel, 0, buffer_a);
    CLSetKernelArgMem(kernel, 1, buffer_b);
    CLSetKernelArgMem(kernel, 2, buffer_c);
    CLSetKernelArg(kernel, 3, (int)vector_size);

    // Execute kernel
    uint work_size = (uint)vector_size;
    CLExecute(context, kernel, 1, &work_size, &work_size);

    // Read results
    CLBufferRead(context, buffer_c, array_c);

    // Verify results
    bool correct = true;
    for(int i = 0; i < vector_size; i++)
    {
        if(array_c[i] != array_a[i] + array_b[i])
        {
            Print("Error at index ", i, ": ", array_c[i],
                  " != ", array_a[i], " + ", array_b[i]);
            correct = false;
            break;
        }
    }

    if(correct)
        Print("Vector addition completed successfully!");

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
    // Release resources
    if(buffer_a != INVALID_HANDLE) CLBufferFree(context, buffer_a);
    if(buffer_b != INVALID_HANDLE) CLBufferFree(context, buffer_b);
    if(buffer_c != INVALID_HANDLE) CLBufferFree(context, buffer_c);
    if(kernel != INVALID_HANDLE) CLKernelFree(kernel);
    if(program != INVALID_HANDLE) CLProgramFree(program);
    if(context != INVALID_HANDLE) CLContextFree(context);
}
```

**OpenCL Kernel (vector_add.cl):**
```opencl
#pragma OPENCL EXTENSION cl_khr_fp64 : enable

__kernel void vector_add(__global const double *a,
                        __global const double *b,
                        __global double *c,
                        const int size)
{
    int i = get_global_id(0);

    if(i < size)
    {
        c[i] = a[i] + b[i];
    }
}
```

## Performance Optimization

### 1. Work Group Size

```mql5
// Query optimal work group size
long max_work_group_size = CLGetInfoInteger(kernel, CL_KERNEL_WORK_GROUP_SIZE);
Print("Max work group size: ", max_work_group_size);

// Set work group size for optimal performance
uint local_work_size = (uint)MathMin(256, max_work_group_size);
uint global_work_size = ((uint)vector_size + local_work_size - 1) /
                        local_work_size * local_work_size;

CLExecute(context, kernel, 1, &local_work_size, &global_work_size);
```

### 2. Memory Alignment

```mql5
// Ensure proper alignment for better performance
#define ALIGNMENT 128

int size_aligned = ((vector_size * sizeof(double)) + ALIGNMENT - 1) /
                   ALIGNMENT * ALIGNMENT;

int buffer = CLBufferCreate(context, size_aligned, CL_MEM_READ_ONLY);
```

### 3. Multiple Kernels

```mql5
// Process multiple arrays simultaneously
kernel1 = CLKernelCreate(program, "process_array1");
kernel2 = CLKernelCreate(program, "process_array2");

// Execute kernels in sequence
CLExecute(context, kernel1, 1, &work_offset, &work_size);
CLExecute(context, kernel2, 1, &work_offset, &work_size);

// Wait for completion
CLExecutionStatus(context);
```

### 4. Local Memory Usage

```mql5
// Use local memory for frequently accessed data
CLSetKernelArgMemLocal(kernel, 2, 1024); // 1KB local memory
```

### 5. Batch Processing

```mql5
// Process larger batches to amortize transfer costs
#define BATCH_SIZE 10000000

for(int i = 0; i < total_data; i += BATCH_SIZE)
{
    int current_batch = MathMin(BATCH_SIZE, total_data - i);

    // Process batch
    ProcessBatch(i, current_batch);
}
```

## Available Functions

| Function | Action |
| --- | --- |
| CLHandleType | Returns the type of an OpenCL handle as a value of the ENUM_OPENCL_HANDLE_TYPE enumeration |
| CLGetInfoInteger | Returns the value of an integer property for an OpenCL object or device |
| CLGetInfoString | Returns string information about an OpenCL object or device |
| CLContextCreate | Creates an OpenCL context |
| CLContextFree | Removes an OpenCL context |
| CLGetDeviceInfo | Receives device property from OpenCL driver |
| CLProgramCreate | Creates an OpenCL program from a source code |
| CLProgramFree | Removes an OpenCL program |
| CLKernelCreate | Creates an OpenCL start function |
| CLKernelFree | Removes an OpenCL start function |
| CLSetKernelArg | Sets a parameter for the OpenCL function |
| CLSetKernelArgMem | Sets an OpenCL buffer as a parameter of the OpenCL function |
| CLSetKernelArgMemLocal | Sets the local buffer as an argument of the kernel function |
| CLBufferCreate | Creates an OpenCL buffer |
| CLBufferFree | Deletes an OpenCL buffer |
| CLBufferWrite | Writes an array into an OpenCL buffer |
| CLBufferRead | Reads an OpenCL buffer into an array |
| CLExecute | Runs an OpenCL program |
| CLExecutionStatus | Returns the OpenCL program execution status |

## Troubleshooting

### Common Issues and Solutions

#### 1. INVALID_HANDLE on Context Creation

**Problem**: `CLContextCreate` returns INVALID_HANDLE

**Solutions**:
- Verify GPU drivers are up to date
- Check if OpenCL runtime is installed
- Try different GPU (if multiple available)
- Restart MetaTrader 5 terminal

#### 2. Kernel Compilation Error 5105

**Problem**: Double type not supported

**Solution**:
```opencl
// Add this directive at the top of your .cl file
#pragma OPENCL EXTENSION cl_khr_fp64 : enable
```

#### 3. CL_OUT_OF_HOST_MEMORY

**Problem**: Insufficient host memory

**Solutions**:
- Reduce buffer sizes
- Process data in batches
- Close other applications
- Use CL_MEM_USE_HOST_PTR for better memory management

#### 4. CL_INVALID_BUFFER_SIZE

**Problem**: Buffer size exceeds device limits

**Solution**:
```mql5
// Check max buffer size
long max_buffer_size = CLGetInfoInteger(0, CL_DEVICE_MAX_MEM_ALLOC_SIZE);
Print("Max buffer size: ", max_buffer_size, " bytes");

// Adjust buffer size accordingly
```

#### 5. Slow Performance

**Problem**: OpenCL slower than CPU

**Solutions**:
- Increase work group size
- Use local memory where possible
- Minimize data transfers between CPU and GPU
- Ensure proper memory alignment
- Process larger batches

#### 6. Kernel Not Executing

**Problem**: CLExecute succeeds but no results

**Debug Steps**:
```mql5
// Check execution status
int status = CLExecutionStatus(context);
Print("Execution status: ", status);

// Verify kernel arguments
// Ensure all buffers are properly bound

// Check work sizes
Print("Global work size: ", global_size);
Print("Local work size: ", local_size);
```

## Best Practices

1. **Always check return values** from OpenCL functions
2. **Release resources properly** in OnDeinit to prevent memory leaks
3. **Use appropriate buffer types**: READ_ONLY for input, WRITE_ONLY for output
4. **Optimize work group sizes** based on your GPU's capabilities
5. **Minimize data transfers** between CPU and GPU memory
6. **Use local memory** for frequently accessed data within kernels
7. **Batch operations** to amortize transfer overhead
8. **Profile performance** to identify bottlenecks
9. **Handle errors gracefully** with informative messages
10. **Test with small datasets** before scaling up

## See Also

- [Matrix and Vector Methods](matrix_and_vector_methods.md) - Math operations
- [ONNX Models](onnx_models.md) - Machine learning integration
- [Resources](https://www.mql5.com/en/docs/runtime/resources) - Resource management
- [Common Functions](common_functions.md) - Utility functions

**Official Documentation**: [MQL5 Working with OpenCL](https://www.mql5.com/en/docs/opencl)
