---
description: Complete MQL5 array functions reference with signatures, examples, and best practices
title: Array Functions
category: Reference
tags: [mql5, arrays, functions, reference]
---

# Array Functions

**Source:** https://www.mql5.com/en/docs/array

## Table of Contents

- [Overview](#overview)
- [Array Basics](#array-basics)
- [Creation and Memory Management](#creation-and-memory-management)
- [Array Information](#array-information)
- [Array Manipulation](#array-manipulation)
- [Array Searching and Sorting](#array-searching-and-sorting)
- [Array Comparison](#array-comparison)
- [Special Array Operations](#special-array-operations)
- [Floating Point Conversion](#floating-point-conversion)
- [Complete Function Reference](#complete-function-reference)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [See Also](#see-also)

## Overview

Arrays in MQL5 are fundamental data structures that can store multiple values of the same type. MQL5 supports arrays up to four dimensions, with each dimension indexed from 0 to size-1.

Array functions provide comprehensive capabilities for:
- Creating and resizing dynamic arrays
- Manipulating array contents (copy, insert, remove, reverse)
- Searching and sorting operations
- Memory management and optimization
- Type conversions for floating-point formats

## Array Basics

### Array Declaration

```mql5
// One-dimensional array
double prices[50];  // Fixed-size array
double dynamic[];   // Dynamic array

// Two-dimensional array
double matrix[10][20];

// Four-dimensional array (maximum)
double hyper[5][5][5][5];
```

### Array Indexing

```mql5
// Standard indexing (0 to size-1)
double arr[5];
arr[0] = 1.0;  // First element
arr[4] = 5.0;  // Last element

// Series indexing (reversed, like timeseries)
ArraySetAsSeries(arr, true);
arr[0] = 5.0;  // Now refers to last element
arr[4] = 1.0;  // Now refers to first element
```

## Creation and Memory Management

### ArrayResize

Resizes the first dimension of a dynamic array and optionally reserves extra memory.

```mql5
int ArrayResize(
   void& array[],           // Array to resize
   int new_size,            // New size
   int reserved_size=0      // Extra memory to reserve (optional)
);
```

**Parameters:**
- `array`: Reference to the array being resized
- `new_size`: New size of the first dimension
- `reserved_size`: Additional elements to reserve for future expansion

**Return Value:** Returns the new size of the array, or -1 if failed.

**Example:**
```mql5
double arr[];

// Resize to 100 elements
int size = ArrayResize(arr, 100);
Print("Array size: ", size);

// Resize with reserved memory for efficient future growth
ArrayResize(arr, 100, 50);  // 100 elements + 50 reserved
```

**Note:** Use `reserved_size` to minimize memory reallocation when frequently growing arrays.

### ArrayFree

Frees the buffer of a dynamic array and sets its size to 0.

```mql5
void ArrayFree(
   void& array[]    // Array to free
);
```

**Parameters:**
- `array`: Array to free

**Return Value:** None.

**Example:**
```mql5
double arr[100];

// Free the array memory
ArrayFree(arr);
Print("Array size after free: ", ArraySize(arr));  // Output: 0
```

**Note:** Only dynamic arrays can be freed. Fixed-size arrays remain unchanged.

### ArrayInitialize

Sets all elements of a numeric array to a single value.

```mql5
int ArrayInitialize(
   void& array[],           // Array to initialize
   void value               // Value to set
);
```

**Parameters:**
- `array`: Array to initialize
- `value`: Value to assign to all elements

**Return Value:** Returns the number of initialized elements.

**Example:**
```mql5
double arr[10];

// Initialize all elements to 0.0
int count = ArrayInitialize(arr, 0.0);
Print("Initialized ", count, " elements");

// Initialize to a specific value
ArrayInitialize(arr, DBL_EMPTY);  // Mark as empty
```

### ArrayFill

Fills an array with the specified value starting from a given position.

```mql5
void ArrayFill(
   void& array[],           // Array to fill
   int start,               // Starting index
   int count,               // Number of elements to fill
   void value               // Value to set
);
```

**Parameters:**
- `array`: Array to fill
- `start`: Starting index
- `count`: Number of elements to fill
- `value`: Value to assign

**Return Value:** None.

**Example:**
```mql5
double arr[10];

// Fill first 5 elements with 1.5
ArrayFill(arr, 0, 5, 1.5);

// Fill elements 5-9 with 2.5
ArrayFill(arr, 5, 5, 2.5);
```

**Note:** Unlike `ArrayInitialize`, `ArrayFill` can target specific ranges.

## Array Information

### ArraySize

Returns the number of elements in the first dimension of an array.

```mql5
int ArraySize(
   const void& array[]    // Array to check
);
```

**Parameters:**
- `array`: Array to query

**Return Value:** Number of elements in the first dimension.

**Example:**
```mql5
double arr[10];
int size = ArraySize(arr);
Print("Array size: ", size);  // Output: 10

// Dynamic array
double dynamic[];
ArrayResize(dynamic, 50);
Print("Dynamic array size: ", ArraySize(dynamic));  // Output: 50
```

### ArrayRange

Returns the number of elements in the specified dimension of an array.

```mql5
int ArrayRange(
   const void& array[],    // Array to check
   int rank_index          // Dimension index
);
```

**Parameters:**
- `array`: Array to query
- `rank_index`: Dimension index (0-3)

**Return Value:** Number of elements in the specified dimension.

**Example:**
```mql5
double matrix[10][20][30];

Print("Dimension 0: ", ArrayRange(matrix, 0));  // Output: 10
Print("Dimension 1: ", ArrayRange(matrix, 1));  // Output: 20
Print("Dimension 2: ", ArrayRange(matrix, 2));  // Output: 30
```

**Note:** Use `ArrayRange` for multidimensional arrays. For 1D arrays, `ArraySize` is equivalent to `ArrayRange(array, 0)`.

### ArrayIsDynamic

Checks whether an array is dynamic.

```mql5
bool ArrayIsDynamic(
   const void& array[]    // Array to check
);
```

**Parameters:**
- `array`: Array to query

**Return Value:** Returns `true` if the array is dynamic, `false` if fixed-size.

**Example:**
```mql5
double fixed[10];
double dynamic[];

Print("Fixed is dynamic: ", ArrayIsDynamic(fixed));  // Output: false
Print("Dynamic is dynamic: ", ArrayIsDynamic(dynamic));  // Output: true
```

### ArrayIsSeries

Checks whether an array is a timeseries (AS_SERIES flag set).

```mql5
bool ArrayIsSeries(
   const void& array[]    // Array to check
);
```

**Parameters:**
- `array`: Array to query

**Return Value:** Returns `true` if the array has reversed indexing, `false` otherwise.

**Example:**
```mql5
double arr[10];

Print("Is series: ", ArrayIsSeries(arr));  // Output: false

ArraySetAsSeries(arr, true);
Print("Is series: ", ArrayIsSeries(arr));  // Output: true
```

### ArrayGetAsSeries

Checks the direction of array indexing.

```mql5
bool ArrayGetAsSeries(
   const void& array[]    // Array to check
);
```

**Parameters:**
- `array`: Array to query

**Return Value:** Returns `true` if array indexing is reversed (like timeseries), `false` if standard.

**Example:**
```mql5
double arr[10];

bool isSeries = ArrayGetAsSeries(arr);
Print("Indexing direction: ", isSeries ? "Reversed" : "Standard");

ArraySetAsSeries(arr, true);
Print("After ArraySetAsSeries: ", ArrayGetAsSeries(arr));  // Output: true
```

### ArraySetAsSeries

Sets the direction of array indexing.

```mql5
bool ArraySetAsSeries(
   void& array[],           // Array to modify
   bool flag                // true = reversed indexing
);
```

**Parameters:**
- `array`: Array to modify
- `flag`: `true` for reversed indexing (timeseries mode), `false` for standard

**Return Value:** Returns `true` on success, `false` on failure.

**Example:**
```mql5
double arr[5] = {1, 2, 3, 4, 5};

// Standard indexing
Print("arr[0]: ", arr[0]);  // Output: 1.0
Print("arr[4]: ", arr[4]);  // Output: 5.0

// Switch to series indexing (reversed)
ArraySetAsSeries(arr, true);
Print("arr[0]: ", arr[0]);  // Output: 5.0 (now last element)
Print("arr[4]: ", arr[4]);  // Output: 1.0 (now first element)
```

**Note:** Useful for working with price data where the most recent data should be at index 0.

## Array Manipulation

### ArrayCopy

Copies one array into another.

```mql5
int ArrayCopy(
   void& dst_array[],           // Destination array
   const void& src_array[],     // Source array
   int dst_start=0,             // Starting index in destination
   int src_start=0,             // Starting index in source
   int count=WHOLE_ARRAY        // Number of elements to copy
);
```

**Parameters:**
- `dst_array`: Destination array
- `src_array`: Source array
- `dst_start`: Starting index in destination array (default: 0)
- `src_start`: Starting index in source array (default: 0)
- `count`: Number of elements to copy (default: all elements)

**Return Value:** Returns the number of copied elements.

**Example:**
```mql5
double source[10] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
double destination[10];

// Copy entire array
int copied = ArrayCopy(destination, source);
Print("Copied ", copied, " elements");

// Copy first 5 elements to position 3
ArrayCopy(destination, source, 3, 0, 5);
```

### ArrayInsert

Inserts elements from a source array into a destination array at a specified position.

```mql5
bool ArrayInsert(
   void& dst_array[],           // Destination array
   const void& src_array[],     // Source array
   uint dst_start,              // Insertion position in destination
   uint src_start=0,            // Starting index in source
   uint count=WHOLE_ARRAY       // Number of elements to insert
);
```

**Parameters:**
- `dst_array`: Destination array (must be dynamic)
- `src_array`: Source array
- `dst_start`: Position where elements will be inserted
- `src_start`: Starting index in source array (default: 0)
- `count`: Number of elements to insert (default: all elements)

**Return Value:** Returns `true` on success, `false` on failure.

**Example:**
```mql5
double arr[] = {1, 2, 6, 7, 8};
double insertArr[] = {3, 4, 5};

// Insert insertArr into arr at position 2
ArrayInsert(arr, insertArr, 2);
// Result: {1, 2, 3, 4, 5, 6, 7, 8}

// Insert single element
double single[] = {4.5};
ArrayInsert(arr, single, 3);
```

**Note:** The destination array must be dynamic. The array size increases automatically.

### ArrayRemove

Removes a specified number of elements from an array starting at a given position.

```mql5
bool ArrayRemove(
   void& array[],              // Array to modify
   uint start,                 // Starting index
   uint count=WHOLE_ARRAY      // Number of elements to remove
);
```

**Parameters:**
- `array`: Array to modify (must be dynamic)
- `start`: Starting index for removal
- `count`: Number of elements to remove (default: all elements from start)

**Return Value:** Returns `true` on success, `false` on failure.

**Example:**
```mql5
double arr[] = {1, 2, 3, 4, 5, 6, 7, 8};

// Remove 3 elements starting at index 2
ArrayRemove(arr, 2, 3);
// Result: {1, 2, 6, 7, 8}

// Remove last element
int size = ArraySize(arr);
ArrayRemove(arr, size - 1, 1);
```

### ArrayReverse

Reverses a specified number of elements in an array starting at a given position.

```mql5
bool ArrayReverse(
   void& array[],              // Array to modify
   uint start=0,               // Starting index
   uint count=WHOLE_ARRAY      // Number of elements to reverse
);
```

**Parameters:**
- `array`: Array to reverse
- `start`: Starting index for reversal (default: 0)
- `count`: Number of elements to reverse (default: all elements)

**Return Value:** Returns `true` on success, `false` on failure.

**Example:**
```mql5
double arr[] = {1, 2, 3, 4, 5, 6, 7, 8};

// Reverse entire array
ArrayReverse(arr);
// Result: {8, 7, 6, 5, 4, 3, 2, 1}

// Reverse only elements from index 2 to 5
ArrayReverse(arr, 2, 4);
// Result from {1, 2, 3, 4, 5, 6, 7, 8}: {1, 2, 6, 5, 4, 3, 7, 8}
```

### ArraySwap

Swaps the contents of two dynamic arrays of the same type.

```mql5
bool ArraySwap(
   void& array1[],             // First array
   void& array2[]              // Second array
);
```

**Parameters:**
- `array1`: First array (must be dynamic)
- `array2`: Second array (must be dynamic)

**Return Value:** Returns `true` on success, `false` on failure.

**Example:**
```mql5
double arr1[] = {1, 2, 3};
double arr2[] = {4, 5, 6, 7, 8};

Print("arr1 size: ", ArraySize(arr1));  // Output: 3
Print("arr2 size: ", ArraySize(arr2));  // Output: 5

// Swap arrays
ArraySwap(arr1, arr2);

Print("arr1 size: ", ArraySize(arr1));  // Output: 5
Print("arr2 size: ", ArraySize(arr2));  // Output: 3
// Now arr1 = {4, 5, 6, 7, 8} and arr2 = {1, 2, 3}
```

**Note:** Both arrays must be dynamic and of the same type.

## Array Searching and Sorting

### ArraySort

Sorts a numeric array by the first dimension.

```mql5
bool ArraySort(
   void& array[],              // Array to sort
   int count=WHOLE_ARRAY,      // Number of elements to sort
   int start=0,                // Starting index
   int direction=MODE_ASCEND   // Sort direction
);
```

**Parameters:**
- `array`: Array to sort
- `count`: Number of elements to sort (default: all)
- `start`: Starting index (default: 0)
- `direction`: `MODE_ASCEND` (default) or `MODE_DESCEND`

**Return Value:** Returns `true` on success, `false` on failure.

**Example:**
```mql5
double arr[] = {5, 2, 8, 1, 9, 3};

// Sort ascending (default)
ArraySort(arr);
// Result: {1, 2, 3, 5, 8, 9}

// Sort descending
ArraySort(arr, WHOLE_ARRAY, 0, MODE_DESCEND);
// Result: {9, 8, 5, 3, 2, 1}

// Sort only first 4 elements
ArraySort(arr, 4, 0);
```

### ArrayBsearch

Returns the index of the first found element in a sorted array using binary search.

```mql5
int ArrayBsearch(
   const void& array[],        // Sorted array to search
   double value                // Value to find
);
```

**Parameters:**
- `array`: Array must be sorted ascending
- `value`: Value to search for

**Return Value:** Returns the index of the found element, or the nearest element if exact match not found.

**Example:**
```mql5
double arr[] = {1, 3, 5, 7, 9, 11, 13, 15};

// Array must be sorted first
ArraySort(arr);

// Search for value 10 (not in array)
int index = ArrayBsearch(arr, 10);
Print("Found at index: ", index);  // Returns index of 9 or 11

// Search for exact value
index = ArrayBsearch(arr, 7);
Print("Found at index: ", index);  // Output: 3

if(arr[index] == 7) {
    Print("Exact match found");
}
```

**Note:** The array must be sorted in ascending order for correct results.

### ArrayMaximum

Searches for the element with the maximum value.

```mql5
int ArrayMaximum(
   const void& array[],        // Array to search
   int count=WHOLE_ARRAY,      // Number of elements to check
   int start=0                 // Starting index
);
```

**Parameters:**
- `array`: Array to search
- `count`: Number of elements to search (default: all)
- `start`: Starting index (default: 0)

**Return Value:** Returns the index of the maximum element.

**Example:**
```mql5
double arr[] = {5, 2, 8, 1, 9, 3};

// Find maximum value index
int maxIndex = ArrayMaximum(arr);
Print("Maximum at index: ", maxIndex);
Print("Maximum value: ", arr[maxIndex]);  // Output: 9.0

// Find maximum in first 4 elements
maxIndex = ArrayMaximum(arr, 4, 0);
Print("Maximum in first 4: ", arr[maxIndex]);  // Output: 8.0
```

### ArrayMinimum

Searches for the element with the minimum value.

```mql5
int ArrayMinimum(
   const void& array[],        // Array to search
   int count=WHOLE_ARRAY,      // Number of elements to check
   int start=0                 // Starting index
);
```

**Parameters:**
- `array`: Array to search
- `count`: Number of elements to search (default: all)
- `start`: Starting index (default: 0)

**Return Value:** Returns the index of the minimum element.

**Example:**
```mql5
double arr[] = {5, 2, 8, 1, 9, 3};

// Find minimum value index
int minIndex = ArrayMinimum(arr);
Print("Minimum at index: ", minIndex);
Print("Minimum value: ", arr[minIndex]);  // Output: 1.0

// Find minimum in last 4 elements
minIndex = ArrayMinimum(arr, 4, 2);
Print("Minimum in last 4: ", arr[minIndex]);
```

## Array Comparison

### ArrayCompare

Returns the result of comparing two arrays.

```mql5
int ArrayCompare(
   const void& array1[],       // First array
   const void& array2[],       // Second array
   int start1=0,               // Starting index in first array
   int start2=0,               // Starting index in second array
   int count=WHOLE_ARRAY       // Number of elements to compare
);
```

**Parameters:**
- `array1`: First array to compare
- `array2`: Second array to compare
- `start1`: Starting index in first array (default: 0)
- `start2`: Starting index in second array (default: 0)
- `count`: Number of elements to compare (default: all)

**Return Value:**
- `0`: Arrays are equal
- `1`: First array is greater
- `-1`: First array is less
- `-2`: Error (arrays have different sizes or invalid parameters)

**Example:**
```mql5
double arr1[] = {1, 2, 3, 4, 5};
double arr2[] = {1, 2, 3, 4, 5};
double arr3[] = {1, 2, 3, 4, 6};

// Compare equal arrays
int result = ArrayCompare(arr1, arr2);
if(result == 0) {
    Print("Arrays are equal");
}

// Compare different arrays
result = ArrayCompare(arr1, arr3);
if(result < 0) {
    Print("arr1 is less than arr3");
}

// Compare portions
result = ArrayCompare(arr1, arr2, 0, 0, 3);  // Compare first 3 elements
Print("First 3 elements comparison: ", result);
```

## Special Array Operations

### ArrayPrint

Prints an array of simple type or simple structure to the journal.

```mql5
void ArrayPrint(
   const void& array[],        // Array to print
   int digits=_Digits,         // Number of decimal places
   const string separator="",  // Separator between elements
   int start=0,                // Starting index
   int end=WHOLE_ARRAY,        // Ending index
   int flags=ARRAYPRINT_HEADER|ARRAYPRINT_ALIGN|ARRAYPRINT_INDEX
);
```

**Parameters:**
- `array`: Array to print
- `digits`: Number of decimal places for double/float (default: `_Digits`)
- `separator`: Separator between elements (default: space)
- `start`: Starting index (default: 0)
- `end`: Ending index (default: last element)
- `flags`: Combination of print flags

**Flags:**
- `ARRAYPRINT_HEADER` - Show header
- `ARRAYPRINT_ALIGN` - Align columns
- `ARRAYPRINT_INDEX` - Show indices
- `ARRAYPRINT_LIMIT` - Limit output to first 100 elements
- `ARRAYPRINT_DATE` - Format datetime elements as dates
- `ARRAYPRINT_DATETIME` - Format datetime elements with time

**Example:**
```mql5
double arr[] = {1.2345, 2.3456, 3.4567, 4.5678};

// Print with default formatting
ArrayPrint(arr);

// Print with 2 decimal places
ArrayPrint(arr, 2);

// Print with custom separator
ArrayPrint(arr, 4, " | ");

// Print specific range
ArrayPrint(arr, _Digits, "", 1, 2);  // Print elements 1-2

// Print without index
ArrayPrint(arr, _Digits, "", 0, WHOLE_ARRAY, ARRAYPRINT_HEADER|ARRAYPRINT_ALIGN);
```

**Output Example:**
```
     0      1      2      3
1.2345 2.3456 3.4567 4.5678
```

## Floating Point Conversion

These functions convert between standard floating-point formats (float, double) and compressed formats (FP16, FP8) for memory-efficient storage or transmission.

### ArrayToFP16

Copies an array of type float or double into an array of type ushort in FP16 format.

```mql5
int ArrayToFP16(
   ushort& dst_array[],        // Destination array (FP16)
   const double& src_array[],  // Source array
   int count=WHOLE_ARRAY,      // Number of elements
   int start=0                 // Starting index
);
```

**Parameters:**
- `dst_array`: Destination array of ushort type
- `src_array`: Source array of float or double type
- `count`: Number of elements to convert (default: all)
- `start`: Starting index in source array (default: 0)

**Return Value:** Returns the number of converted elements.

**Example:**
```mql5
double srcArray[] = {1.1, 2.2, 3.3, 4.4, 5.5};
ushort fp16Array[];

// Convert to FP16 format
int converted = ArrayToFP16(fp16Array, srcArray);
Print("Converted ", converted, " elements to FP16");

// Convert back
double dstArray[];
ArrayFromFP16(dstArray, fp16Array);
```

### ArrayFromFP16

Copies an array of type ushort (FP16 format) into an array of float or double type.

```mql5
int ArrayFromFP16(
   double& dst_array[],        // Destination array
   const ushort& src_array[],  // Source array (FP16)
   int count=WHOLE_ARRAY,      // Number of elements
   int start=0                 // Starting index
);
```

**Parameters:**
- `dst_array`: Destination array of float or double type
- `src_array`: Source array of ushort type (FP16 format)
- `count`: Number of elements to convert (default: all)
- `start`: Starting index in source array (default: 0)

**Return Value:** Returns the number of converted elements.

**Example:**
```mql5
ushort fp16Array[] = {16388, 16900, 17412};  // FP16 values
double dstArray[];

// Convert from FP16 to double
int converted = ArrayFromFP16(dstArray, fp16Array);
Print("Converted ", converted, " elements from FP16");
ArrayPrint(dstArray, 5);
```

### ArrayToFP8

Copies an array of type float or double into an array of type uchar in FP8 format.

```mql5
int ArrayToFP8(
   uchar& dst_array[],         // Destination array (FP8)
   const double& src_array[],  // Source array
   int count=WHOLE_ARRAY,      // Number of elements
   int start=0,                // Starting index
   int format_type             // FP8 format type
);
```

**Parameters:**
- `dst_array`: Destination array of uchar type
- `src_array`: Source array of float or double type
- `count`: Number of elements to convert (default: all)
- `start`: Starting index in source array (default: 0)
- `format_type`: FP8 format specification (E4M3 or E5M2)

**Return Value:** Returns the number of converted elements.

**Example:**
```mql5
double srcArray[] = {1.0, 2.0, 3.0, 4.0, 5.0};
uchar fp8Array[];

// Convert to FP8 format (E4M3)
int converted = ArrayToFP8(fp8Array, srcArray, WHOLE_ARRAY, 0, 0);
Print("Converted ", converted, " elements to FP8");
```

### ArrayFromFP8

Copies an array of type uchar (FP8 format) into an array of float or double type.

```mql5
int ArrayFromFP8(
   double& dst_array[],        // Destination array
   const uchar& src_array[],   // Source array (FP8)
   int count=WHOLE_ARRAY,      // Number of elements
   int start=0,                // Starting index
   int format_type             // FP8 format type
);
```

**Parameters:**
- `dst_array`: Destination array of float or double type
- `src_array`: Source array of uchar type (FP8 format)
- `count`: Number of elements to convert (default: all)
- `start`: Starting index in source array (default: 0)
- `format_type`: FP8 format specification (E4M3 or E5M2)

**Return Value:** Returns the number of converted elements.

**Example:**
```mql5
uchar fp8Array[] = {0x3E, 0x40, 0x42};  // FP8 values
double dstArray[];

// Convert from FP8 to double
int converted = ArrayFromFP8(dstArray, fp8Array, WHOLE_ARRAY, 0, 0);
Print("Converted ", converted, " elements from FP8");
ArrayPrint(dstArray, 5);
```

## Complete Function Reference

| Function | Description | Array Type |
| --- | --- | --- |
| **Creation & Memory** | | |
| `ArrayResize` | Sets new size in first dimension, optionally reserves memory | Dynamic |
| `ArrayFree` | Frees buffer of dynamic array, sets size to 0 | Dynamic |
| `ArrayInitialize` | Sets all elements to a single value | Any |
| `ArrayFill` | Fills specified range with a value | Any |
| **Information** | | |
| `ArraySize` | Returns number of elements in first dimension | Any |
| `ArrayRange` | Returns number of elements in specified dimension | Any |
| `ArrayIsDynamic` | Checks if array is dynamic | Any |
| `ArrayIsSeries` | Checks if array has AS_SERIES flag | Any |
| `ArrayGetAsSeries` | Checks direction of array indexing | Any |
| `ArraySetAsSeries` | Sets direction of array indexing | Any |
| **Manipulation** | | |
| `ArrayCopy` | Copies one array into another | Any |
| `ArrayInsert` | Inserts elements into array | Dynamic |
| `ArrayRemove` | Removes elements from array | Dynamic |
| `ArrayReverse` | Reverses elements in array | Dynamic |
| `ArraySwap` | Swaps contents of two dynamic arrays | Dynamic |
| **Searching & Sorting** | | |
| `ArraySort` | Sorts array by first dimension | Any |
| `ArrayBsearch` | Binary search in sorted array | Any |
| `ArrayMaximum` | Finds index of maximum value | Any |
| `ArrayMinimum` | Finds index of minimum value | Any |
| **Comparison** | | |
| `ArrayCompare` | Compares two arrays | Any |
| **Special Operations** | | |
| `ArrayPrint` | Prints array contents to journal | Any |
| **FP Conversion** | | |
| `ArrayToFP16` | Converts float/double to FP16 (ushort) | Any |
| `ArrayFromFP16` | Converts FP16 to float/double | Any |
| `ArrayToFP8` | Converts float/double to FP8 (uchar) | Any |
| `ArrayFromFP8` | Converts FP8 to float/double | Any |

## Practical Examples

### Example 1: Working with Dynamic Arrays

```mql5
// Declare dynamic array
double prices[];

// Resize with reserved memory for efficient growth
ArrayResize(prices, 100, 50);

// Fill with sample data
for(int i = 0; i < 100; i++) {
    prices[i] = i * 1.5;
}

// Print array info
Print("Array size: ", ArraySize(prices));
Print("Is dynamic: ", ArrayIsDynamic(prices));
Print("Is series: ", ArrayIsSeries(prices));

// Find min/max
int minIdx = ArrayMinimum(prices);
int maxIdx = ArrayMaximum(prices);
Print("Min: ", prices[minIdx], " at index ", minIdx);
Print("Max: ", prices[maxIdx], " at index ", maxIdx);

// Free memory when done
ArrayFree(prices);
Print("Size after free: ", ArraySize(prices));
```

### Example 2: Array Manipulation

```mql5
double arr[] = {1, 2, 3, 4, 5};

// Insert elements
double insertArr[] = {2.5, 3.5};
ArrayInsert(arr, insertArr, 2);
// Result: {1, 2, 2.5, 3.5, 3, 4, 5}

// Remove elements
ArrayRemove(arr, 3, 1);
// Result: {1, 2, 2.5, 3, 4, 5}

// Reverse array
ArrayReverse(arr);
// Result: {5, 4, 3, 2.5, 2, 1}

// Sort ascending
ArraySort(arr);
// Result: {1, 2, 2.5, 3, 4, 5}
```

### Example 3: Timeseries Arrays

```mql5
// Simulate price data (newest last)
double closePrices[5] = {1.1000, 1.1010, 1.1020, 1.1030, 1.1040};

// Convert to timeseries (index 0 = newest)
ArraySetAsSeries(closePrices, true);

// Now index 0 is the most recent price
Print("Current price: ", closePrices[0]);   // Output: 1.1040
Print("Previous price: ", closePrices[1]);  // Output: 1.1030

// Check if series
if(ArrayGetAsSeries(closePrices)) {
    Print("Array is in timeseries mode");
}

// Switch back to normal indexing
ArraySetAsSeries(closePrices, false);
Print("First price: ", closePrices[0]);  // Output: 1.1000
```

### Example 4: Multidimensional Arrays

```mql5
// 2D array (matrix)
double matrix[3][4] = {
    {1, 2, 3, 4},
    {5, 6, 7, 8},
    {9, 10, 11, 12}
};

// Get dimensions
int rows = ArrayRange(matrix, 0);  // 3
int cols = ArrayRange(matrix, 1);  // 4

Print("Matrix dimensions: ", rows, "x", cols);

// Access elements
Print("Element [1][2]: ", matrix[1][2]);  // Output: 7

// Print all elements
for(int i = 0; i < rows; i++) {
    for(int j = 0; j < cols; j++) {
        Print("matrix[", i, "][", j, "] = ", matrix[i][j]);
    }
}
```

### Example 5: Array Comparison and Copying

```mql5
double original[] = {1, 2, 3, 4, 5};
double copy[];

// Copy array
ArrayResize(copy, ArraySize(original));
ArrayCopy(copy, original);

// Compare arrays
if(ArrayCompare(original, copy) == 0) {
    Print("Arrays are identical");
}

// Modify copy and compare again
copy[2] = 99;
int result = ArrayCompare(original, copy);
if(result != 0) {
    Print("Arrays differ");
}
```

### Example 6: Binary Search

```mql5
double sortedArray[] = {10, 20, 30, 40, 50, 60, 70, 80, 90, 100};

// Array must be sorted for binary search
ArraySort(sortedArray);

// Search for existing value
int index = ArrayBsearch(sortedArray, 50);
Print("Found 50 at index: ", index);

// Search for non-existing value (finds nearest)
index = ArrayBsearch(sortedArray, 55);
Print("55 not found, nearest index: ", index);
Print("Value at index: ", sortedArray[index]);

// Verify exact match
if(sortedArray[index] == 55) {
    Print("Exact match found");
} else {
    Print("Exact match not found, nearest is ", sortedArray[index]);
}
```

### Example 7: Array Print with Formatting

```mql5
double data[] = {1.234567, 2.345678, 3.456789, 4.567890};

// Default printing
Print("--- Default ---");
ArrayPrint(data);

// With 2 decimal places
Print("--- 2 decimals ---");
ArrayPrint(data, 2);

// Custom separator
Print("--- Custom separator ---");
ArrayPrint(data, 4, " | ");

// Without index
Print("--- No index ---");
ArrayPrint(data, _Digits, "", 0, WHOLE_ARRAY, ARRAYPRINT_HEADER|ARRAYPRINT_ALIGN);

// Specific range
Print("--- Range 1-2 ---");
ArrayPrint(data, 4, "", 1, 2);
```

### Example 8: Efficient Array Growth

```mql5
double dynamicArray[];
int capacity = 0;

// Start with initial size and reserve
int initialSize = 100;
int reserveSize = 50;
ArrayResize(dynamicArray, initialSize, reserveSize);
capacity = initialSize + reserveSize;

// Add elements efficiently
int count = 0;
for(int i = 0; i < 200; i++) {
    // Check if we need to resize
    if(count >= ArraySize(dynamicArray)) {
        // Grow by reserveSize to minimize reallocations
        int newSize = ArraySize(dynamicArray) + reserveSize;
        ArrayResize(dynamicArray, newSize);
    }
    dynamicArray[count++] = i * 1.1;
}

Print("Final capacity: ", ArraySize(dynamicArray));
Print("Elements used: ", count);

// Trim to actual size
ArrayResize(dynamicArray, count);
Print("Trimmed size: ", ArraySize(dynamicArray));
```

## Best Practices

### 1. Use Reserved Memory for Growing Arrays

When working with arrays that need to grow frequently, use the `reserved_size` parameter to minimize memory reallocation:

```mql5
// Good - reserves extra memory
ArrayResize(arr, 100, 50);  // 100 elements + 50 reserved

// Avoid - frequent reallocation
for(int i = 0; i < 1000; i++) {
    ArrayResize(arr, i + 1);  // Reallocation every iteration
}
```

### 2. Always Check Array Bounds

Accessing array elements out of bounds can cause critical errors:

```mql5
// Good
int size = ArraySize(arr);
if(size > 0 && index < size) {
    value = arr[index];
}

// Bad - may cause crash
value = arr[index];  // No bounds checking
```

### 3. Initialize Arrays Before Use

Uninitialized arrays contain random values:

```mql5
double arr[10];
ArrayInitialize(arr, 0.0);  // Initialize to known value

// Or use ArrayFill for specific ranges
ArrayFill(arr, 0, 5, 1.0);  // Fill first 5 with 1.0
```

### 4. Free Dynamic Arrays When Done

Release memory when dynamic arrays are no longer needed:

```mql5
double largeArray[];
ArrayResize(largeArray, 1000000);

// ... use the array ...

// Free memory when done
ArrayFree(largeArray);
```

### 5. Use Appropriate Search Method

Choose the right search method based on array state:

```mql5
// For sorted arrays - use binary search (faster)
ArraySort(arr);
int index = ArrayBsearch(arr, value);

// For unsorted arrays - use linear search
for(int i = 0; i < ArraySize(arr); i++) {
    if(arr[i] == value) {
        index = i;
        break;
    }
}
```

### 6. Leverage ArrayCompare for Data Validation

Compare arrays before and after operations:

```mql5
double original[];
double modified[];

// ... perform operations ...

if(ArrayCompare(original, modified) != 0) {
    Print("Arrays differ - data modified");
}
```

### 7. Use ArrayPrint for Debugging

Quickly inspect array contents during development:

```mql5
// Simple debug output
ArrayPrint(arr);

// Formatted output
ArrayPrint(arr, 2, " | ", 0, WHOLE_ARRAY,
           ARRAYPRINT_HEADER|ARRAYPRINT_ALIGN|ARRAYPRINT_INDEX);
```

### 8. Consider Timeseries Mode for Price Data

Use AS_SERIES flag for time-based data where newest data should be at index 0:

```mql5
double closePrices[100];

// Set as timeseries (newest at index 0)
ArraySetAsSeries(closePrices, true);

// Now access like this:
double currentPrice = closePrices[0];
double previousPrice = closePrices[1];
double oldestPrice = closePrices[99];
```

### 9. Use ArraySwap for Efficient Buffer Exchange

Swap array contents instead of copying when exchanging buffers:

```mql5
double buffer1[];
double buffer2[];

// Good - efficient swap
ArraySwap(buffer1, buffer2);

// Avoid - slower copy operation
double temp[];
ArrayCopy(temp, buffer1);
ArrayCopy(buffer1, buffer2);
ArrayCopy(buffer2, temp);
```

### 10. Validate Array Operations

Always check return values for array operations:

```mql5
// Good - check return value
int newSize = ArrayResize(arr, 100);
if(newSize < 0) {
    Print("ArrayResize failed");
    return;
}

// Good - check operation success
if(!ArrayInsert(arr, srcArray, position)) {
    Print("ArrayInsert failed");
}
```

## See Also

- [String Functions](strings.md) - Text and string manipulation
- [Math Functions](math_functions.md) - Mathematical operations
- [Trading Functions](trading_functions.md) - Order management and trading operations
- [Indicators](indicators.md) - Technical indicator functions
- [MQL5 Reference - Array Functions](https://www.mql5.com/en/docs/array) - Official documentation

---

**Last Updated:** 2025
**Version:** 1.0
