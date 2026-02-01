---
title: Language Basics
source: https://www.mql5.com/en/docs/basics
fetched: 2025-02-01
category: Language
---

# Language Basics

## Table of Contents
- [Overview](#overview)
- [Syntax Overview](#syntax-overview)
- [Data Types](#data-types)
- [Operations and Expressions](#operations-and-expressions)
- [Operators](#operators)
- [Functions](#functions)
- [Variables](#variables)
- [Preprocessor](#preprocessor)
- [Object-Oriented Programming](#object-oriented-programming)
- [Best Practices](#best-practices)
- [See Also](#see-also)

## Overview

The MetaQuotes Language 5 (MQL5) is an object-oriented high-level programming language intended for writing automated trading strategies, custom technical indicators for the analysis of various financial markets. It allows not only to write a variety of expert systems, designed to operate in real time, but also create their own graphical tools to help you make trade decisions.

MQL5 is based on the concept of the popular programming language C++. As compared to MQL4, the new language now has enumerations, structures, classes and event handling. By increasing the number of embedded main types, the interaction of executable programs in MQL5 with other applications through dll is now as easy as possible. MQL5 syntax is similar to the syntax of C++, and this makes it easy to translate into it programs from modern programming languages.

## Syntax Overview

MQL5 syntax is similar to C++ with some trading-specific additions:

### Comments
```mql5
// Single-line comment

/* Multi-line
   comment */
```

### Identifiers
- Can contain letters, digits, and underscores
- Must start with a letter or underscore
- Case-sensitive
- Maximum length: 31 characters

### Reserved Words
`bool`, `break`, `case`, `class`, `continue`, `default`, `do`, `double`, `else`, `enum`, `false`, `for`, `if`, `int`, `return`, `string`, `struct`, `switch`, `true`, `void`, `while`

## Data Types

### Basic Types

| Type | Size | Range | Description |
|------|------|-------|-------------|
| `char` | 1 byte | -128 to 127 | Character |
| `uchar` | 1 byte | 0 to 255 | Unsigned character |
| `short` | 2 bytes | -32,768 to 32,767 | Short integer |
| `ushort` | 2 bytes | 0 to 65,535 | Unsigned short |
| `int` | 4 bytes | -2^31 to 2^31-1 | Integer |
| `uint` | 4 bytes | 0 to 2^32-1 | Unsigned integer |
| `long` | 8 bytes | -2^63 to 2^63-1 | Long integer |
| `ulong` | 8 bytes | 0 to 2^64-1 | Unsigned long |
| `float` | 4 bytes | ±3.4E38 (7 digits) | Floating point |
| `double` | 8 bytes | ±1.7E308 (15 digits) | Double precision |
| `bool` | 1 byte | true/false | Boolean |
| `string` | variable | Text strings | String |
| `color` | 4 bytes | RGB color | Color |
| `datetime` | 8 bytes | Date/time | Timestamp |

### Type Casting
```mql5
double price = 1.2345;
int intPrice = (int)price;  // Explicit cast

string str = "123.45";
double num = StringToDouble(str);  // Conversion function
```

## Operations and Expressions

### Arithmetic Operations
```mql5
int a = 10, b = 3;
int sum = a + b;      // 13
int diff = a - b;     // 7
int prod = a * b;     // 30
int quot = a / b;     // 3 (integer division)
int rem = a % b;      // 1 (remainder)
double div = a / b;   // 3.3333...
```

### Comparison Operations
```mql5
a == b   // Equal
a != b   // Not equal
a < b    // Less than
a > b    // Greater than
a <= b   // Less or equal
a >= b   // Greater or equal
```

### Logical Operations
```mql5
bool result = true && false;  // false (AND)
result = true || false;        // true (OR)
result = !true;                // false (NOT)
```

### Bitwise Operations
```mql5
int a = 5, b = 3;
int c = a & b;   // 1 (bitwise AND)
c = a | b;       // 7 (bitwise OR)
c = a ^ b;       // 6 (bitwise XOR)
c = ~a;          // -6 (bitwise NOT)
c = a << 1;      // 10 (left shift)
c = a >> 1;      // 2 (right shift)
```

## Operators

### Conditional Operator
```mql5
if(condition) {
    // code if true
} else if(otherCondition) {
    // code if other condition true
} else {
    // code if all false
}

// Ternary operator
int max = (a > b) ? a : b;
```

### Loop Operators
```mql5
// For loop
for(int i = 0; i < 10; i++) {
    // loop body
}

// While loop
while(condition) {
    // loop body
}

// Do-while loop
do {
    // loop body
} while(condition);

// Break and continue
for(int i = 0; i < 10; i++) {
    if(i == 5) continue;  // Skip iteration
    if(i == 8) break;     // Exit loop
}
```

### Switch Operator
```mql5
switch(value) {
    case 1:
        // code for value 1
        break;
    case 2:
    case 3:
        // code for value 2 or 3
        break;
    default:
        // code for other values
}
```

## Functions

### Function Declaration
```mql5
double CalculateProfit(double openPrice, double closePrice, double lots) {
    double profit = (closePrice - openPrice) * lots;
    return profit;
}
```

### Function Call
```mql5
double result = CalculateProfit(1.1000, 1.1050, 0.1);
```

### Default Parameters
```mql5
void PrintMessage(string message, int level = 0) {
    Print("Level ", level, ": ", message);
}

// Can be called as:
PrintMessage("Hello");           // level = 0
PrintMessage("Hello", 1);        // level = 1
```

## Variables

### Declaration and Initialization
```mql5
int          i = 0;
double       price = 1.2345;
string       symbol = "EURUSD";
bool         enabled = true;
datetime     now = TimeCurrent();
```

### Scope
```mql5
int globalVar = 100;  // Global variable

void Function() {
    int localVar = 50;  // Local variable

    {
        int blockVar = 25;  // Block scope
    }
}
```

### Static Variables
```mql5
void Counter() {
    static int count = 0;  // Retains value between calls
    count++;
    Print("Count: ", count);
}
```

## Preprocessor

### Define Constants
```mql5
#define MAX_POSITIONS  10
#define VERSION        "1.0.0"
```

### Conditional Compilation
```mql5
#define DEBUG_MODE

void Function() {
    #ifdef DEBUG_MODE
        Print("Debug: Function called");
    #endif
}
```

### Include Files
```mql5
#include <Trade/Trade.mqh>     // Standard library
#include "MyInclude.mqh"       // Custom file
```

### Import Functions
```mql5
#import "user32.dll"
    int MessageBoxA(int hWnd, string lpText, string lpCaption, int uType);
#import
```

## Object-Oriented Programming

### Class Declaration
```mql5
class CTrader {
private:
    double      m_lotSize;
    int         m_magicNumber;

public:
    CTrader() {  // Constructor
        m_lotSize = 0.1;
        m_magicNumber = 12345;
    }

    ~CTrader() { }  // Destructor

    void SetLotSize(double lot) {
        m_lotSize = lot;
    }

    double GetLotSize() {
        return m_lotSize;
    }
};
```

### Class Usage
```mql5
CTrader trader;
trader.SetLotSize(0.2);
double lot = trader.GetLotSize();
```

### Inheritance
```mql5
class CAdvancedTrader : public CTrader {
public:
    void TrailingStop() {
        // Additional functionality
    }
};
```

## Best Practices

### Variable Naming
```mql5
// Good - descriptive names
double averagePrice;
int numberOfTrades;
string accountCurrency;

// Bad - unclear names
double p;
int n;
string s;
```

### Constants
```mql5
// Use input parameters or defines
input int MAX_TRADES = 10;

// Or
#define MAX_TRADES 10

// Not hardcoded magic numbers
int maxTrades = 10;  // Less clear
```

### Error Handling
```mql5
// Always check return values
int handle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);
if(handle == INVALID_HANDLE) {
    Print("Error creating indicator: ", GetLastError());
    return INIT_FAILED;
}
```

### Memory Management
```mql5
// Always release resources
void OnDeinit(const int reason) {
    if(handle != INVALID_HANDLE)
        IndicatorRelease(handle);
}
```

## See Also

- [Language Basics Reference](language_basics.md) - Detailed language reference
- [Constants and Enumerations](constants_enums.md) - Predefined constants
- [Array Functions](arrays.md) - Array operations
- [String Functions](strings.md) - String functions
- [Mathematical Functions](math.md) - Mathematical functions
- [Operators](operators.md) - Operator reference
- [Variables](variables.md) - Variable declarations and scope
- [Data Types](types.md) - Type system
- [Object-Oriented Programming](oop.md) - OOP features

**Official Documentation:** [MQL5 Language Basics](https://www.mql5.com/en/docs/basics)
