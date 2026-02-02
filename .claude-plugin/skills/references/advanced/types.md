# MQL5 Data Types

## Overview

MQL5 is a strongly typed language where variables must be declared with specific types. Data types determine the kind of values a variable can hold and the operations that can be performed on them.

## Processing Speed

Different data types are processed at different rates:

- **Integer data**: Fastest processing
- **Floating-point data**: Slower (requires special co-processor)
- **String data**: Slowest (due to dynamic memory allocation)

## Basic Data Types

### Integer Types

#### Signed Integers

```mql5
char    // 1 byte, -128 to 127
short   // 2 bytes, -32,768 to 32,767
int     // 4 bytes, -2,147,483,648 to 2,147,483,647
long    // 8 bytes, -9,223,372,036,854,775,808 to 9,223,372,036,854,775,807
```

#### Unsigned Integers

```mql5
uchar   // 1 byte, 0 to 255
ushort  // 2 bytes, 0 to 65,535
uint    // 4 bytes, 0 to 4,294,967,295
ulong   // 8 bytes, 0 to 18,446,744,073,709,551,615
```

### Boolean Type

```mql5
bool    // 1 byte, true or false
```

**Example:**
```mql5
bool isTrading = true;
bool isActive = false;

if (isTrading) {
    Print("Trading is active");
}
```

### Floating-Point Types

#### Double Precision

```mql5
double  // 8 bytes, approximately 15-16 decimal digits
```

**Example:**
```mql5
double a = 12.111;
double b = -956.1007;
double price = 1.23456;
```

#### Single Precision

```mql5
float   // 4 bytes, approximately 6-7 decimal digits
```

**Example:**
```mql5
float c = 0.0001;
float d = 16;
```

**Best Practice:** Use `double` for price data and financial calculations to maintain precision.

### String Type

```mql5
string  // Dynamic array of characters
```

**Example:**
```mql5
string message = "Hello, MQL5!";
string empty = "";

// String concatenation
string greeting = "Hello, " + "World!";

// String functions
int length = StringLen(message);
string upper = StringToUpper(message);
```

### Color Type

```mql5
color   // Integer representing RGB color
```

**Examples:**
```mql5
// Named colors
color c1 = clrRed;
color c2 = clrBlue;
color c3 = clrGreen;

// RGB values
color c4 = C'255,0,0';        // Red
color c5 = C'0x44,0xB9,0xE6'; // Custom color

// From integer
color c6 = 0xFF0000;          // Red
```

### Datetime Type

```mql5
datetime  // Unsigned integer, seconds since 00:00 January 1, 1970
```

**Examples:**
```mql5
// Current time
datetime now = TimeCurrent();

// Literal values
datetime d1 = D'2004.01.01 00:00';
datetime d2 = D'2025.12.31 23:59:59';

// Conversion
string timeStr = TimeToString(now, TIME_DATE|TIME_SECONDS);
```

### Enumeration Types

```mql5
enum  // User-defined set of named constants
```

**Example:**
```mql5
enum ENUM_TRADE_STATE {
    TRADE_NONE,
    TRADE_PENDING,
    TRADE_OPEN,
    TRADE_CLOSED
};

ENUM_TRADE_STATE state = TRADE_OPEN;
```

## Complex Data Types

### Structures

Structures are composite data types that group related variables.

**Example:**
```mql5
struct MyTime {
    int hour;     // 0-23
    int minute;   // 0-59
    int second;   // 0-59
};

struct MqlTradeRequest {
    ENUM_TRADE_REQUEST_ACTIONS action;
    ulong magic;
    double volume;
    double price;
    double sl;
    double tp;
    string comment;
};

// Usage
MyTime currentTime;
currentTime.hour = 14;
currentTime.minute = 30;
currentTime.second = 45;
```

### Classes

Classes are extended structures that can contain methods and support inheritance.

**Example:**
```mql5
class CPerson {
private:
    string m_first_name;
    string m_last_name;

public:
    // Default constructor
    CPerson() {
        m_first_name = "";
        m_last_name = "";
    }

    // Parameterized constructor
    CPerson(string first, string last) {
        m_first_name = first;
        m_last_name = last;
    }

    // Method
    void PrintName() {
        PrintFormat("Name: %s %s", m_first_name, m_last_name);
    }
};

// Usage
CPerson person("John", "Doe");
person.PrintName();
```

### Unions

Unions allow the same memory location to store different data types.

**Example:**
```mql5
union LongDouble {
    long long_value;
    double double_value;
};

// Usage
LongDouble converter;
converter.double_value = MathArcsin(2.0);
PrintFormat("Double=%f, Integer=%I64X", converter.double_value, converter.long_value);
```

## Type Casting

### Implicit Type Casting

```mql5
int i = 10;
double d = i;        // int is implicitly converted to double
```

### Explicit Type Casting

```mql5
double d = 3.14;
int i = (int)d;      // Explicit cast, truncates decimal part

// Using type functions
string str = (string)123;
datetime dt = (datetime)1234567890;
```

### Type Checking

```mql5
// Check type at runtime
typename(variable);

// Example
double value = 10.5;
Print(typename(value));  // Output: "double"
```

## Arrays

### Static Arrays

```mql5
int arr[50];                    // 1D array of 50 integers
double matrix[7][50];           // 2D array
string names[100];              // Array of strings

// Initialization
int numbers[5] = {1, 2, 3, 4, 5};
double prices[3] = {1.1, 2.2, 3.3};
```

### Dynamic Arrays

```mql5
int dynamicArray[];             // Dynamic array
ArrayResize(dynamicArray, 100); // Set size

// Built-in methods
int size = dynamicArray.Size();           // Get size
dynamicArray.Fill(0);                     // Fill with value
dynamicArray.Free();                      // Release memory
```

### Array Indexing

- Array indices start at **0**
- Last element index = array_size - 1
- Accessing out of bounds causes critical error

```mql5
int arr[5] = {10, 20, 30, 40, 50};
arr[0] = 100;        // First element
arr[4] = 500;        // Last element (not arr[5])
```

## Special Types

### Void

```mql5
void  // Indicates no type or no return value
```

**Example:**
```mql5
void OnStart() {
    // Function with no return value
}

void OnTick() {
    // Event handler with no parameters or return value
}
```

## Constants

### Literal Constants

```mql5
123           // Integer constant
3.14          // Double constant
'c'           // Character constant
"hello"       // String constant
```

### Named Constants

```mql5
#define MAX_ORDERS 10
#define STOP_LOSS_PIPS 50

// Usage
if (orderCount < MAX_ORDERS) {
    // Open order
}
```

## Best Practices

### 1. Use Appropriate Types

```mql5
// Good
double price = 1.2345;
int barCount = 100;
bool isActive = true;

// Avoid
double price = 1;        // Should use int for whole numbers
int barCount = 100.5;    // Loses precision
```

### 2. Initialize Variables

```mql5
// Good
double price = 0.0;
int count = 0;
string message = "";

// Risky
double price;     // Uninitialized value
int count;        // May contain garbage
```

### 3. Use Const for Constants

```mql5
const int MAX_ATTEMPTS = 3;
const double MIN_LOT = 0.01;

// Prevents accidental modification
```

### 4. Type Safety

```mql5
// Explicit casting when needed
double price = 1.2345;
int cents = (int)(price * 100);

// Check types before operations
if (typename(value) == "double") {
    // Safe to perform double operations
}
```

## Memory Considerations

- **char/uchar**: 1 byte
- **short/ushort**: 2 bytes
- **int/uint/float/color/datetime**: 4 bytes
- **long/ulong/double**: 8 bytes
- **bool**: 1 byte
- **string**: Dynamic (depends on content)

## See Also

- [Variables](variables.md)
- [Operators](operators.md)
- [Functions](function.md)
- [OOP](oop.md)
