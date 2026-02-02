# MQL5 Array Functions Reference

Complete reference for array manipulation functions in MQL5.

## Array Fundamentals

Arrays in MQL5:
- Can be maximum four-dimensional
- Each dimension is indexed from 0 to size-1
- Can be static or dynamic
- Can be timeseries (special indexing)

**Example:**
```mql5
// One-dimensional array of 50 elements
double prices[50];
prices[0] = 1.0;    // First element
prices[49] = 2.0;   // Last element

// Dynamic array
double dynamic[];
ArrayResize(dynamic, 100);

// Multi-dimensional array
double matrix[10][20];
```

---

## Function Index

| Function | Description |
|----------|-------------|
| ArrayBsearch | Binary search in sorted array |
| ArrayCopy | Copies one array into another |
| ArrayCompare | Compares two arrays |
| ArrayFree | Frees dynamic array buffer |
| ArrayGetAsSeries | Checks array indexing direction |
| ArrayInitialize | Sets all elements to a single value |
| ArrayFill | Fills array with specified value |
| ArrayIsSeries | Checks whether array is a timeseries |
| ArrayIsDynamic | Checks whether array is dynamic |
| ArrayMaximum | Finds element with maximal value |
| ArrayMinimum | Finds element with minimal value |
| ArrayPrint | Prints array contents to journal |
| ArrayRange | Returns number of elements in specified dimension |
| ArrayResize | Sets new size in first dimension |
| ArrayInsert | Inserts elements from source array |
| ArrayRemove | Removes elements from array |
| ArrayReverse | Reverses elements in array |
| ArraySetAsSeries | Sets direction of array indexing |
| ArraySize | Returns number of elements in array |
| ArraySort | Sorts numeric arrays by first dimension |
| ArraySwap | Swaps contents of two dynamic arrays |
| ArrayToFP16 | Converts float/double to FP16 (ushort) |
| ArrayToFP8 | Converts float/double to FP8 (uchar) |
| ArrayFromFP16 | Converts FP16 (ushort) to float/double |
| ArrayFromFP8 | Converts FP8 (uchar) to float/double |

---

## ArrayBsearch

**Syntax:** `int ArrayBsearch(const void& array[], double value, int count = WHOLE_ARRAY, int start = 0, int direction = MODE_ASCEND)`

**Description:** Performs binary search in a sorted array. Returns the index of the first found element.

**Parameters:**
- `array[]` - Numeric array to search (must be sorted)
- `value` - Value to search for
- `count` - Optional. Number of elements to check (default: `WHOLE_ARRAY`)
- `start` - Optional. Starting position (default: `0`)
- `direction` - Optional. Search direction: `MODE_ASCEND` or `MODE_DESCEND` (default: `MODE_ASCEND`)

**Return Value:** Returns the index of the found element, or the nearest index if exact match not found.

**Example:**
```mql5
double arr[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
int index = ArrayBsearch(arr, 3.0);
// index = 2

int nearest = ArrayBsearch(arr, 3.7);
// nearest = 3 (nearest to 3.7)
```

**Requirements:**
- Array MUST be sorted before using binary search
- Use `ArraySort()` to sort the array first
- Faster than linear search for large arrays

**Performance:** O(log n) - very efficient for large sorted arrays

---

## ArrayCopy

**Syntax:** `int ArrayCopy(void& dst_array[], const void& src_array[], int dst_start = 0, int src_start = 0, int count = WHOLE_ARRAY)`

**Description:** Copies one array into another.

**Parameters:**
- `dst_array[]` - Destination array
- `src_array[]` - Source array
- `dst_start` - Optional. Starting index in destination (default: `0`)
- `src_start` - Optional. Starting index in source (default: `0`)
- `count` - Optional. Number of elements to copy (default: `WHOLE_ARRAY`)

**Return Value:** Returns the number of elements copied.

**Example:**
```mql5
double source[5] = {1.0, 2.0, 3.0, 4.0, 5.0};
double destination[5];

int copied = ArrayCopy(destination, source);
// copied = 5
// destination now contains {1.0, 2.0, 3.0, 4.0, 5.0}

// Partial copy
ArrayCopy(destination, source, 0, 2, 3);
// Copies elements 2,3,4 from source to destination starting at 0
```

---

## ArrayCompare

**Syntax:** `int ArrayCompare(const void& array1[], const void& array2[], int count = WHOLE_ARRAY, int start1 = 0, int start2 = 0)`

**Description:** Compares two arrays of simple types or custom structures without complex objects.

**Parameters:**
- `array1[]` - First array to compare
- `array2[]` - Second array to compare
- `count` - Optional. Number of elements to compare (default: `WHOLE_ARRAY`)
- `start1` - Optional. Starting position in first array (default: `0`)
- `start2` - Optional. Starting position in second array (default: `0`)

**Return Value:**
- `1` - first array is greater than second
- `0` - arrays are equal
- `-1` - first array is less than second

**Example:**
```mql5
double arr1[3] = {1.0, 2.0, 3.0};
double arr2[3] = {1.0, 2.0, 3.0};
double arr3[3] = {1.0, 2.0, 4.0};

int result1 = ArrayCompare(arr1, arr2);
// result1 = 0 (equal)

int result2 = ArrayCompare(arr1, arr3);
// result2 = -1 (arr1 < arr3)
```

---

## ArrayFree

**Syntax:** `bool ArrayFree(object& array[])`

**Description:** Frees the buffer of a dynamic array and sets its size to 0.

**Parameters:**
- `array[]` - Dynamic array to free

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
double dynamicArray[];
ArrayResize(dynamicArray, 1000);

// Use array...
ArrayFree(dynamicArray);
// Size is now 0, memory is released
```

**Performance Considerations:**
- Use when array is no longer needed to free memory
- Automatically called on function exit for local arrays
- Important for long-running applications with large temporary arrays

---

## ArrayGetAsSeries

**Syntax:** `bool ArrayGetAsSeries(const void& array[])`

**Description:** Checks the direction of array indexing.

**Parameters:**
- `array[]` - Array to check

**Return Value:** Returns `true` if array is timeseries (reversed indexing), `false` if normal indexing.

**Example:**
```mql5
double arr[5];
bool isSeries = ArrayGetAsSeries(arr);
// isSeries = false (normal indexing)

ArraySetAsSeries(arr, true);
isSeries = ArrayGetAsSeries(arr);
// isSeries = true (timeseries indexing)
```

**Understanding Timeseries:**
- Normal: `arr[0]` is first element, `arr[4]` is last
- Timeseries: `arr[0]` is last element (current), `arr[4]` is first (oldest)
- Timeseries matches price data: index 0 = current bar, index 1 = previous bar

---

## ArrayInitialize

**Syntax:** `int ArrayInitialize(void& array[], double value)`

**Description:** Sets all elements of a numeric array to a single value.

**Parameters:**
- `array[]` - Array to initialize
- `value` - Value to set all elements to

**Return Value:** Returns the number of initialized elements.

**Example:**
```mql5
double arr[5];
int count = ArrayInitialize(arr, 0.0);
// All elements are now 0.0
// count = 5

double prices[100];
ArrayInitialize(prices, EMPTY_VALUE);  // Initialize with empty value
```

**Common Initialization Values:**
- `0.0` - Zero
- `EMPTY_VALUE` - Empty value for indicators
- `DBL_MAX` - Maximum double value
- `-1` - Negative one for flags

---

## ArrayFill

**Syntax:** `int ArrayFill(void& array[], int start, int count, double value)`

**Description:** Fills a specified range of array elements with a value.

**Parameters:**
- `array[]` - Array to fill
- `start` - Starting index
- `count` - Number of elements to fill
- `value` - Value to fill with

**Return Value:** Returns the number of elements filled.

**Example:**
```mql5
double arr[10];
ArrayInitialize(arr, 0.0);

// Fill elements 3-7 with 1.0
ArrayFill(arr, 3, 5, 1.0);
// arr = {0, 0, 0, 1, 1, 1, 1, 1, 0, 0}
```

---

## ArrayIsSeries

**Syntax:** `bool ArrayIsSeries(const void& array[])`

**Description:** Checks whether an array is a timeseries (like price data from CopyRates).

**Parameters:**
- `array[]` - Array to check

**Return Value:** Returns `true` if array is a timeseries, `false` otherwise.

**Example:**
```mql5
double close[];
CopyClose(_Symbol, PERIOD_CURRENT, 0, 100, close);

bool isSeries = ArrayIsSeries(close);
// isSeries = true (timeseries array)
```

---

## ArrayIsDynamic

**Syntax:** `bool ArrayIsDynamic(const void& array[])`

**Description:** Checks whether an array is dynamic (can be resized).

**Parameters:**
- `array[]` - Array to check

**Return Value:** Returns `true` if array is dynamic, `false` if static.

**Example:**
```mql5
double staticArray[10];    // Static
double dynamicArray[];     // Dynamic

bool isDynamic1 = ArrayIsDynamic(staticArray);
// isDynamic1 = false

bool isDynamic2 = ArrayIsDynamic(dynamicArray);
// isDynamic2 = true
```

---

## ArrayMaximum

**Syntax:** `int ArrayMaximum(const double& array[], int count = WHOLE_ARRAY, int start = 0)`

**Description:** Searches for the element with the maximum value.

**Parameters:**
- `array[]` - Array to search
- `count` - Optional. Number of elements to check (default: `WHOLE_ARRAY`)
- `start` - Optional. Starting position (default: `0`)

**Return Value:** Returns the index of the maximum element.

**Example:**
```mql5
double arr[5] = {3.0, 1.0, 5.0, 2.0, 4.0};
int maxIndex = ArrayMaximum(arr);
// maxIndex = 2

double maxValue = arr[maxIndex];
// maxValue = 5.0
```

---

## ArrayMinimum

**Syntax:** `int ArrayMinimum(const double& array[], int count = WHOLE_ARRAY, int start = 0)`

**Description:** Searches for the element with the minimum value.

**Parameters:**
- `array[]` - Array to search
- `count` - Optional. Number of elements to check (default: `WHOLE_ARRAY`)
- `start` - Optional. Starting position (default: `0`)

**Return Value:** Returns the index of the minimum element.

**Example:**
```mql5
double arr[5] = {3.0, 1.0, 5.0, 2.0, 4.0};
int minIndex = ArrayMinimum(arr);
// minIndex = 1

double minValue = arr[minIndex];
// minValue = 1.0
```

---

## ArrayPrint

**Syntax:** `void ArrayPrint(const void& array[], const string separator = NULL, int continue_line = -1, int start = 0, int end = -1, int limits = ArraySize(array))`

**Description:** Prints an array of simple type or simple structure to the Experts log.

**Parameters:**
- `array[]` - Array to print
- `separator` - Optional. Separator between fields (default: space/tab)
- `continue_line` - Optional. Line continuation flag (default: `-1`)
- `start` - Optional. Starting index (default: `0`)
- `end` - Optional. Ending index (default: `-1`)
- `limits` - Optional. Maximum elements to print

**Example:**
```mql5
double arr[5] = {1.1, 2.2, 3.3, 4.4, 5.5};
ArrayPrint(arr, ", ", 0, 0, 4);
// Output to journal:
// 1.1, 2.2, 3.3, 4.4, 5.5
```

---

## ArrayRange

**Syntax:** `int ArrayRange(const void& array[], int rank_index)`

**Description:** Returns the number of elements in the specified dimension of an array.

**Parameters:**
- `array[]` - Array to check
- `rank_index` - Dimension index (0-based)

**Return Value:** Returns the number of elements in the specified dimension.

**Example:**
```mql5
double arr2D[3][5];  // 2D array: 3 rows, 5 columns

int rows = ArrayRange(arr2D, 0);
// rows = 3

int cols = ArrayRange(arr2D, 1);
// cols = 5
```

**Difference from ArraySize:**
- `ArraySize()` - Total elements in all dimensions
- `ArrayRange()` - Elements in specific dimension

---

## ArrayResize

**Syntax:** `int ArrayResize(object& array[], int new_size, int reserve_size = 0)`

**Description:** Sets a new size for the first dimension of a dynamic array.

**Parameters:**
- `array[]` - Dynamic array to resize
- `new_size` - New size of the array
- `reserve_size` - Optional. Additional buffer size for future growth (default: `0`)

**Return Value:** Returns the number of elements in the resized array, or `-1` on error.

**Example:**
```mql5
double arr[];
ArrayResize(arr, 100);  // Resize to 100 elements

// Reserve additional space to minimize reallocations
ArrayResize(arr, 100, 50);  // Size 100, buffer for 150
```

**Performance Considerations:**
- Can be expensive operation if called frequently
- Use `reserve_size` when expecting growth
- More efficient to allocate once with reserve than multiple resizes

**Best Practice:**
```mql5
// Less efficient
double arr[];
for(int i = 0; i < 100; i++) {
    ArrayResize(arr, i + 1);  // Reallocation each iteration
    arr[i] = i * 1.0;
}

// More efficient
double arr[];
ArrayResize(arr, 100);  // Allocate once
for(int i = 0; i < 100; i++) {
    arr[i] = i * 1.0;
}
```

---

## ArrayInsert

**Syntax:** `bool ArrayInsert(void& dst_array[], const void& src_array[], int dst_start, int src_start = 0, int count = WHOLE_ARRAY)`

**Description:** Inserts elements from a source array into a destination array at a specified position.

**Parameters:**
- `dst_array[]` - Destination array (must be dynamic)
- `src_array[]` - Source array
- `dst_start` - Position in destination to insert at
- `src_start` - Optional. Starting position in source (default: `0`)
- `count` - Optional. Number of elements to insert (default: `WHOLE_ARRAY`)

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
double dest[5] = {1, 2, 3, 4, 5};
double src[3] = {10, 20, 30};

ArrayInsert(dest, src, 2);
// dest = {1, 2, 10, 20, 30, 3, 4, 5}
```

---

## ArrayRemove

**Syntax:** `bool ArrayRemove(void& array[], int start, int count = WHOLE_ARRAY)`

**Description:** Removes a specified number of elements from an array starting at a specified position.

**Parameters:**
- `array[]` - Array to modify (must be dynamic)
- `start` - Starting position to remove from
- `count` - Optional. Number of elements to remove (default: `WHOLE_ARRAY`)

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
double arr[5] = {1, 2, 3, 4, 5};

ArrayRemove(arr, 1, 2);
// arr = {1, 4, 5}  (removed elements at positions 1 and 2)
```

---

## ArrayReverse

**Syntax:** `bool ArrayReverse(void& array[], int start = 0, int count = WHOLE_ARRAY)`

**Description:** Reverses the order of elements in an array or a portion of an array.

**Parameters:**
- `array[]` - Array to reverse
- `start` - Optional. Starting position (default: `0`)
- `count` - Optional. Number of elements to reverse (default: `WHOLE_ARRAY`)

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
double arr[5] = {1, 2, 3, 4, 5};

ArrayReverse(arr);
// arr = {5, 4, 3, 2, 1}

// Partial reverse
double arr2[5] = {1, 2, 3, 4, 5};
ArrayReverse(arr2, 1, 3);
// arr2 = {1, 4, 3, 2, 5}
```

---

## ArraySetAsSeries

**Syntax:** `bool ArraySetAsSeries(const void& array[], bool flag)`

**Description:** Sets the direction of array indexing. Reverses the indexing order.

**Parameters:**
- `array[]` - Array to modify
- `flag` - `true` for timeseries indexing, `false` for normal

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
double arr[5] = {1, 2, 3, 4, 5};

ArraySetAsSeries(arr, true);
// Now arr[0] = 5, arr[1] = 4, arr[2] = 3, arr[3] = 2, arr[4] = 1

// Useful for indicator buffers
double buffer[];
ArraySetAsSeries(buffer, true);  // Match price data indexing
```

**Use Case:**
```mql5
// When working with price data
double close[];
CopyClose(_Symbol, PERIOD_CURRENT, 0, 100, close);
ArraySetAsSeries(close, true);

// Now close[0] is current bar, close[1] is previous bar
double currentPrice = close[0];
double previousPrice = close[1];
```

---

## ArraySize

**Syntax:** `int ArraySize(const void& array[])`

**Description:** Returns the total number of elements in an array.

**Parameters:**
- `array[]` - Array to check

**Return Value:** Returns the total number of elements.

**Example:**
```mql5
double arr1[10];
int size1 = ArraySize(arr1);
// size1 = 10

double arr2[3][5];  // 3 x 5 = 15 elements
int size2 = ArraySize(arr2);
// size2 = 15
```

**Difference from ArrayRange:**
```mql5
double arr2D[3][5];
int totalElements = ArraySize(arr2D);     // 15
int dim0 = ArrayRange(arr2D, 0);          // 3
int dim1 = ArrayRange(arr2D, 1);          // 5
```

---

## ArraySort

**Syntax:** `bool ArraySort(void& array[], int count = WHOLE_ARRAY, int start = 0, int direction = MODE_ASCEND)`

**Description:** Sorts the first dimension of a numeric array.

**Parameters:**
- `array[]` - Array to sort
- `count` - Optional. Number of elements to sort (default: `WHOLE_ARRAY`)
- `start` - Optional. Starting position (default: `0`)
- `direction` - Optional. `MODE_ASCEND` or `MODE_DESCEND` (default: `MODE_ASCEND`)

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
double arr[5] = {5.0, 2.0, 4.0, 1.0, 3.0};

ArraySort(arr);
// arr = {1.0, 2.0, 3.0, 4.0, 5.0}

// Descending order
ArraySort(arr, WHOLE_ARRAY, 0, MODE_DESCEND);
// arr = {5.0, 4.0, 3.0, 2.0, 1.0}
```

**Sorting Multi-dimensional Arrays:**
```mql5
// Only sorts first dimension
double matrix[3][2] = {{3,1}, {2,2}, {1,3}};
ArraySort(matrix);
// matrix = {{1,3}, {2,2}, {3,1}}  (rows sorted by first element)
```

---

## ArraySwap

**Syntax:** `bool ArraySwap(void& array1[], void& array2[])`

**Description:** Swaps the contents of two dynamic arrays of the same type.

**Parameters:**
- `array1[]` - First array
- `array2[]` - Second array

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
double arr1[3] = {1, 2, 3};
double arr2[3] = {4, 5, 6};

ArraySwap(arr1, arr2);
// arr1 = {4, 5, 6}
// arr2 = {1, 2, 3}
```

**Performance Considerations:**
- Very efficient - swaps pointers, not data
- Much faster than manual element-by-element copying
- Useful for buffer swapping in algorithms

---

## ArrayToFP16 / ArrayFromFP16

**Syntax:**
```mql5
int ArrayToFP16(ushort& dst_array[], const double& src_array[], int count = WHOLE_ARRAY, int start = 0)
int ArrayFromFP16(double& dst_array[], const ushort& src_array[], int count = WHOLE_ARRAY, int start = 0)
```

**Description:** Converts between double/float arrays and FP16 (half-precision floating point) stored in ushort arrays.

**Parameters:**
- `dst_array[]` - Destination array
- `src_array[]` - Source array
- `count` - Optional. Number of elements to convert
- `start` - Optional. Starting position

**Return Value:** Returns the number of elements converted.

**Use Case:**
- Memory optimization for ML models
- Reducing memory footprint by 50%
- Trading precision for space

---

## ArrayToFP8 / ArrayFromFP8

**Syntax:**
```mql5
int ArrayToFP8(uchar& dst_array[], const double& src_array[], int count = WHOLE_ARRAY, int start = 0)
int ArrayFromFP8(double& dst_array[], const uchar& src_array[], int count = WHOLE_ARRAY, int start = 0)
```

**Description:** Converts between double/float arrays and FP8 (8-bit floating point) stored in uchar arrays.

**Parameters:**
- `dst_array[]` - Destination array
- `src_array[]` - Source array
- `count` - Optional. Number of elements to convert
- `start` - Optional. Starting position

**Return Value:** Returns the number of elements converted.

**Use Case:**
- Maximum memory compression
- ML model optimization
- ONNX model integration

---

## Performance Best Practices

### 1. Pre-allocate Arrays
```mql5
// Less efficient
double arr[];
for(int i = 0; i < 1000; i++) {
    ArrayResize(arr, i + 1);
}

// More efficient
double arr[];
ArrayResize(arr, 1000);
```

### 2. Use Reserve for Growing Arrays
```mql5
double arr[];
ArrayResize(arr, 0, 1000);  // Reserve space
// Array can grow up to 1000 without reallocation
```

### 3. Use ArraySwap for Buffer Swapping
```mql5
// Fast buffer swap
double buffer1[], buffer2[];
// ... process buffer1 ...
ArraySwap(buffer1, buffer2);  // Instant swap
```

### 4. Use Binary Search on Sorted Arrays
```mql5
ArraySort(prices);
int index = ArrayBsearch(prices, targetValue);  // O(log n)
```

---

## Common Use Cases

### Find Highest and Lowest Prices
```mql5
double close[];
CopyClose(_Symbol, PERIOD_CURRENT, 0, 100, close);

int maxIndex = ArrayMaximum(close);
int minIndex = ArrayMinimum(close);

double highest = close[maxIndex];
double lowest = close[minIndex];
```

### Initialize Indicator Buffer
```mql5
double buffer[];
ArrayResize(buffer, rates_total);
ArrayInitialize(buffer, EMPTY_VALUE);
ArraySetAsSeries(buffer, true);  // Match price indexing
```

### Remove Invalid Elements
```mql5
double data[100] = {1, 2, EMPTY_VALUE, 4, 5};

// Compact array: remove EMPTY_VALUE
int writePos = 0;
for(int i = 0; i < ArraySize(data); i++) {
    if(data[i] != EMPTY_VALUE) {
        data[writePos++] = data[i];
    }
}
ArrayResize(data, writePos);
```

### Sort and Search
```mql5
double prices[5] = {1.2345, 1.2350, 1.2330, 1.2360, 1.2340};

ArraySort(prices);
// prices = {1.2330, 1.2340, 1.2345, 1.2350, 1.2360}

int index = ArrayBsearch(prices, 1.2342);
// Finds nearest match
```

### Working with Multi-dimensional Arrays
```mql5
double matrix[10][20];  // 10 rows, 20 columns

int rows = ArrayRange(matrix, 0);    // 10
int cols = ArrayRange(matrix, 1);    // 20

// Access element at row 3, column 5
matrix[3][5] = 1.0;
```

### Buffer Swapping in Indicators
```mql5
double buffer1[], buffer2[];

// OnCalculate
ArraySwap(buffer1, buffer2);
// Process new data into buffer1
```

---

## Memory Management

### Dynamic vs Static Arrays
```mql5
// Static - fixed size
double staticArray[100];

// Dynamic - can be resized
double dynamicArray[];
ArrayResize(dynamicArray, 100);
```

### Free Memory
```mql5
double largeArray[];
ArrayResize(largeArray, 1000000);

// Use array...

// Free when done
ArrayFree(largeArray);
```

### Check Array Type
```mql5
double arr[10];

if(ArrayIsDynamic(arr)) {
    // Can resize
    ArrayResize(arr, 20);
} else {
    Print("Cannot resize static array");
}
```

---

## Array and Timeseries

When working with price data, understanding timeseries arrays is crucial:

```mql5
double close[];
CopyClose(_Symbol, PERIOD_CURRENT, 0, 100, close);

// Without SetAsSeries (normal indexing)
// close[0] = oldest bar
// close[99] = newest bar

// With SetAsSeries (timeseries indexing)
ArraySetAsSeries(close, true);
// close[0] = current bar (newest)
// close[1] = previous bar
// close[99] = oldest bar
```

**Best Practice for Indicator Buffers:**
```mql5
double buffer[];
ArraySetAsSeries(buffer, true);  // Always match price data indexing
```

---

## Error Handling

```mql5
double arr[];
if(ArrayResize(arr, 1000000) < 0) {
    Print("ArrayResize failed: insufficient memory");
    return;
}

if(!ArrayIsDynamic(arr)) {
    Print("Cannot resize static array");
}
```

---

## See Also

- [String Functions](strings.md) - Working with strings
- [Trading Functions](trading_functions.md) - Trading operations
- [Math Functions](mathematics.md) - Mathematical operations
- [Matrix and Vector Methods](matrix_vector_methods.md) - Advanced linear algebra
