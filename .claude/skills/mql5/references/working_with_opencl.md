---
title: Working with OpenCL
source: https://www.mql5.com/en/docs/opencl
fetched: 2025-02-01
category: Advanced
---

# Working with OpenCL

## Table of Contents
- [Overview](#overview)
- [OpenCL Overview](#opencl-overview)
- [Double Type Support](#double-type-support)
- [Source Code Organization](#source-code-organization)
- [Error Handling](#error-handling)
- [Function Categories](#function-categories)
- [See Also](#see-also)

## Overview

OpenCL programs are used for performing computations on video cards that support OpenCL 1.1 or higher. Modern video cards contain hundreds of small specialized processors that can simultaneously perform simple mathematical operations with incoming data streams.

## Documentation Content

### OpenCL Overview

OpenCL programs are used for performing computations on video cards that support OpenCL 1.1 or higher. Modern video cards contain hundreds of small specialized processors that can simultaneously perform simple mathematical operations with incoming data streams. The OpenCL language organizes parallel computing and provides greater speed for a certain class of tasks.

### Double Type Support

In some graphic cards working with the double type numbers is disabled by default. This can lead to compilation error 5105. To enable support for the double type numbers, please add the following directive to your OpenCL program:

```opencl
#pragma OPENCL EXTENSION cl_khr_fp64 : enable
```

However if a graphic card doesn't support double, enabling this directive won't be of help.

### Source Code Organization

It is recommended to write the source code for OpenCL in separate CL files, which can later be included in the MQL5 program using the resource variables.

### Error Handling

To get information about the last error in an OpenCL program, use the CLGetInfoInteger and CLGetInfoString functions that allow getting the error code and text description.

#### Getting the Last Error Code

To get the latest OpenCL error, call CLGetInfoInteger, while the handle parameter is ignored (can be set to zero).

**Description of errors**: https://registry.khronos.org/OpenCL/specs/3.0-unified/html/OpenCL_API.html#CL_SUCCESS

**Example**:
```mql5
//--- the first 'handle' parameter is ignored when getting the last error code
int code = (int)CLGetInfoInteger(0, CL_LAST_ERROR);
```

#### Getting Error Text Description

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

### Function Categories

- **Context Management**: Create and manage OpenCL contexts
- **Buffer Management**: Create and manage memory buffers
- **Program Execution**: Compile and execute OpenCL kernels
- **Error Handling**: Get error codes and descriptions

## See Also

- [Matrix and Vector Methods](matrix_and_vector_methods.md) - Math operations
- [ONNX Models](onnx_models.md) - Machine learning
- [Resources](https://www.mql5.com/en/docs/runtime/resources) - Resource management

**Official Documentation:** [MQL5 Working with OpenCL](https://www.mql5.com/en/docs/opencl)