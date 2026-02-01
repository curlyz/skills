---
title: Preprocessor
source: https://www.mql5.com/en/docs/basis/preprosessor
fetched: 2025-02-01
description: Complete reference of MQL5 preprocessor directives including #define, #include, #import, and conditional compilation
---

# Preprocessor

## Table of Contents

1. [Overview](#overview)
2. [Macro Substitution (#define)](#macro-substitution-define)
3. [Program Properties (#property)](#program-properties-property)
4. [Including Files (#include)](#including-files-include)
5. [Importing Functions (#import)](#importing-functions-import)
6. [Conditional Compilation](#conditional-compilation)
7. [Predefined Macros](#predefined-macros)
8. [Best Practices](#best-practices)
9. [See Also](#see-also)

## Overview

The preprocessor is a special subsystem of the MQL5 compiler that prepares program source code before compilation. Preprocessor directives begin with `#` and enhance code readability, structure, and flexibility.

**Available Directives:**

| Directive | Purpose |
|-----------|---------|
| `#define` | Define macros and constants |
| `#property` | Set program properties |
| `#include` | Include external files |
| `#import` | Import functions from DLLs/EX5s |
| `#ifdef`, `#ifndef`, `#endif` | Conditional compilation |
| `#else`, `#elif` | Alternative conditions |

## Macro Substitution (#define)

Defines symbolic constants and macros for code substitution.

### Simple Constants

```mql5
// Define constants
#define MAX_POSITIONS    10
#define STOP_LOSS_PIPS  50
#define TAKE_PROFIT_PIPS 100
#define VERSION         "1.0.0"

// Usage in code
void OnStart() {
    for(int i = 0; i < MAX_POSITIONS; i++) {
        Print("Position ", i);
    }
}
```

### Macros with Parameters

```mql5
// Simple macro
#define SQUARE(x) ((x) * (x))
double result = SQUARE(5);  // 25

// Multi-line macro using line continuation
#define FOR_EACH(index, array) \
    for(int index = 0, max_##index = ArraySize(array); \
        index < max_##index; \
        index++)

// Usage
double prices[5] = {1.1, 1.2, 1.3, 1.4, 1.5};
FOR_EACH(i, prices) {
    PrintFormat("Price[%d] = %f", i, prices[i]);
}
```

### Token Pasting (`##`)

Concatenates tokens in macro definitions.

```mql5
// Create unique variable names
#define UNIQUE_VAR(name) unique_##name

int UNIQUE_VAR(counter) = 0;  // Becomes: int unique_counter = 0

// Practical example: Generate getter/setter names
#define GETTER(name) Get_##name
#define SETTER(name) Set_##name

class CTradeManager {
    double m_lotSize;

public:
    double GETTER(LotSize)() { return m_lotSize; }      // Get_LotSize()
    void SETTER(LotSize)(double lot) { m_lotSize = lot; } // Set_LotSize()
};
```

### Stringification (`#`)

Converts macro arguments to strings.

```mql5
#define PRINT_VAR(x) Print(#x " = ", x)

int value = 42;
PRINT_VAR(value);  // Output: value = 42

// Practical debugging macro
#define DEBUG_MSG(msg) Print(__FILE__ "(", __LINE__, "): " msg)

DEBUG_MSG("Entering function");  // Output: file.mq5(10): Entering function
```

### Conditional Macros

```mql5
// Debug logging macro
#define DEBUG_MODE

#ifdef DEBUG_MODE
    #define DEBUG_LOG(msg) Print("DEBUG: ", msg)
#else
    #define DEBUG_LOG(msg)  // Empty in release
#endif

// Usage
DEBUG_LOG("Function called");

// Platform-specific code
#ifdef __MQL5__
    // MQL5-specific code
    #define ORDER_TYPE_BUY ORDER_TYPE_BUY
#else
    // MQL4 compatibility
    #define ORDER_TYPE_BUY 0
#endif
```

## Program Properties (#property)

Sets program metadata and behavior properties.

```mql5
// Basic properties
#property strict                      // Strict compilation mode
#property copyright "Trader Name"     // Copyright info
#property link      "https://site.com" // Website link
#property version   "1.00"            // Version
#property description "My EA"         // Description

// Indicator properties
#property indicator_chart_window      // Display in main chart
#property indicator_separate_window   // Display in separate window
#property indicator_buffers 2         // Number of indicator buffers
#property indicator_plots   1         // Number of plots
#property indicator_minimum 0         // Minimum scale value
#property indicator_maximum 100       // Maximum scale value
#property indicator_color1  clrBlue   // Plot color
#property indicator_style1  STYLE_SOLID // Plot style
#property indicator_width1  2         // Plot width

// Script properties
#property script_show_inputs          // Show input dialog
#property script_show_confirm         // Show confirmation dialog

// Library properties
#property library                     // Mark as library
#property strict                      // Strict type checking

// Practical EA example
#property strict
#property copyright "Trading Bot Inc."
#property link      "https://tradingbot.com"
#property version   "2.5.0"
#property description "Multi-currency scalping EA"

// Input parameters are displayed as properties
input int      StopLoss = 50;         // Stop Loss (points)
input int      TakeProfit = 100;      // Take Profit (points)
input double   LotSize = 0.1;         // Lot size
input bool     UseTrailing = true;    // Use trailing stop
```

## Including Files (#include)

Inserts contents of external files into the program.

```mql5
// Include standard library files
#include <Trade\Trade.mqh>            // Angle brackets: standard library
#include <Arrays\ArrayObj.mqh>
#include <Math\Stat\Math.mqh>

// Include custom files
#include "MyFunctions.mqh"            // Quotes: current directory
#include "include\helpers.mqh"         // Subdirectory

// Practical example: Trading EA
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Indicators\Indicators.mqh>

// Include guard pattern (recommended)
#ifndef MY_TRADE_FUNCTIONS_MQH
#define MY_TRADE_FUNCTIONS_MQH

// Function declarations
bool OpenBuy(double lots);
bool OpenSell(double lots);
void CloseAllPositions();

#endif

// Include order matters
// 1. System includes first
#include <Trade\Trade.mqh>

// 2. Custom includes after
#include "MyConstants.mqh"
#include "MyHelpers.mqh"
```

## Importing Functions (#import)

Imports functions from external libraries (DLL or EX5).

### DLL Import

```mql5
// Import Windows API functions
#import "user32.dll"
    int MessageBoxA(int hWnd, string lpText, string lpCaption, int uType);
    int MessageBeep(int uType);
#import

// Usage
void OnStart() {
    MessageBoxA(0, "Hello from MQL5!", "Message", 0);
    MessageBeep(0x00000040);  // MB_ICONEXCLAMATION
}

// Practical example: File operations
#import "kernel32.dll"
    bool MoveFileW(string from, string to);
    bool DeleteFileW(string file);
#import

void MoveFile(string from, string to) {
    if(!MoveFileW(from, to)) {
        Print("Failed to move file. Error: ", GetLastError());
    }
}
```

### EX5 Import

```mql5
// Import from other MQL5 programs
#import "MyLibrary.ex5"
    double CalculateSMA(double& prices[], int period);
    string GetVersion();
#import

// Usage
void OnStart() {
    double prices[10];
    // Fill array...
    double sma = CalculateSMA(prices, 5);
    string ver = GetVersion();
}
```

### Advanced Import

```mql5
// Import with specific calling convention
#import "MyDLL.dll"
    // Import function with pointer parameter
    int ProcessData(double& arr[], int size);

    // Import string function
    string GetErrorMessage(int errorCode);

    // Import void function
    void Initialize();
#import

// Practical example: Custom indicator import
#import "CustomIndicator.ex5"
    int Init(string symbol, ENUM_TIMEFRAMES period, int param1, double param2);
    double GetValue(int handle, int buffer, int shift);
    void Release(int handle);
#import

int indicatorHandle = Init(Symbol(), PERIOD_CURRENT, 14, 0.5);
```

## Conditional Compilation

Selectively compile code based on conditions.

### Basic Conditional Compilation

```mql5
// Simple ifdef
#define DEBUG_BUILD

#ifdef DEBUG_BUILD
    Print("Debug version");
#else
    Print("Release version");
#endif

// ifndef (if not defined)
#ifndef VERSION
    #define VERSION "1.0.0"
#endif

// elif and else
#define TRADING_MODE 2

#if TRADING_MODE == 1
    Print("Conservative mode");
#elif TRADING_MODE == 2
    Print("Moderate mode");
#elif TRADING_MODE == 3
    Print("Aggressive mode");
#else
    Print("Unknown mode");
#endif
```

### Platform Detection

```mql5
// MQL5 vs MQL4
#ifdef __MQL5__
    // MQL5-specific code
    #define ORDER_TYPE_BUY ORDER_TYPE_BUY
    #define ORDER_TYPE_SELL ORDER_TYPE_SELL
#else
    // MQL4 code
    #define ORDER_TYPE_BUY 0
    #define ORDER_TYPE_SELL 1
#endif

// Check bitness
#ifdef __MQL5__
    #ifdef __x64__
        Print("MQL5 64-bit");
    #else
        Print("MQL5 32-bit");
    #endif
#endif
```

### Feature Flags

```mql5
// Define features
#define ENABLE_TRAILING_STOP
#define ENABLE_BREAK_EVEN
// #define ENABLE_LOGGER

// Use features in code
void ManagePosition() {
    #ifdef ENABLE_TRAILING_STOP
        UpdateTrailingStop();
    #endif

    #ifdef ENABLE_BREAK_EVEN
        UpdateBreakEven();
    #endif

    #ifdef ENABLE_LOGGER
        LogPositionState();
    #endif
}

// Debug logging
#ifdef ENABLE_LOGGER
    #define LOG(msg) Print("LOG: ", msg)
#else
    #define LOG(msg)
#endif

// Usage
LOG("Processing tick");
```

### Configuration Macros

```mql5
// Configuration file
#define ACCOUNT_TYPE STANDARD
#define MAX_POSITIONS 5
#define USE_MONEY_MGMT

// Conditional logic based on config
#if ACCOUNT_TYPE == STANDARD
    double minLot = 0.1;
    double maxLot = 10.0;
#elif ACCOUNT_TYPE == MICRO
    double minLot = 0.01;
    double maxLot = 1.0;
#elif ACCOUNT_TYPE == CENT
    double minLot = 0.01;
    double maxLot = 100.0;
#endif

#ifdef USE_MONEY_MGMT
    double lotSize = CalculateOptimalLot();
#else
    double lotSize = FIXED_LOT_SIZE;
#endif
```

## Predefined Macros

MQL5 provides built-in macros for compile-time information.

```mql5
void OnStart() {
    // File information
    Print("File: ", __FILE__);              // Current file name
    Print("Line: ", __LINE__);              // Current line number
    Print("Function: ", __FUNCTION__);      // Current function name

    // Compilation information
    Print("MQL5 Version: ", __MQL5BUILD__); // MQL5 build number
    Print("Date: ", __DATE__);              // Compilation date
    Print("Time: ", __TIME__);              // Compilation time

    // Bitness
    #ifdef __x64__
        Print("64-bit mode");
    #else
        Print("32-bit mode");
    #endif
}

// Practical logging macro
#define LOG_INFO(msg) \
    Print(__FILE__ ":", __LINE__, " in " + __FUNCTION__ + "(): " + msg)

void MyFunction() {
    LOG_INFO("Starting execution");
    // Function code...
    LOG_INFO("Completed execution");
}
// Output:
// MyEA.mq5:42 in MyFunction(): Starting execution
// MyEA.mq5:45 in MyFunction(): Completed execution
```

## Best Practices

### 1. Use Upper Case for Macros

```mql5
// Good
#define MAX_POSITIONS 10
#define MIN_LOT_SIZE 0.01

// Avoid (lowercase looks like variables)
#define max_positions 10
```

### 2. Parenthesize Macro Parameters

```mql5
// Good - safe with expressions
#define SQUARE(x) ((x) * (x))
int result = SQUARE(2 + 3);  // 25

// Bad - unsafe
#define SQUARE_BAD(x) x * x
int result = SQUARE_BAD(2 + 3);  // 11 (evaluates as 2 + 3 * 2 + 3)
```

### 3. Use Include Guards

```mql5
// In header file: MyHeader.mqh
#ifndef MY_HEADER_MQH
#define MY_HEADER_MQH

// Declarations here...

#endif  // MY_HEADER_MQH
```

### 4. Prefer Constants Over Macros When Possible

```mql5
// Better - type-safe, debuggable
const int MAX_POSITIONS = 10;
const double MIN_LOT = 0.01;

// Use macros for:
// - Conditional compilation
// - Code generation
// - Version-specific code
```

### 5. Document Complex Macros

```mql5
// Macro to iterate over array with element index
// Usage: FOR_EACH(index, array) { ... }
// Creates: for(int index = 0, max_index = ArraySize(array); index < max_index; index++)
#define FOR_EACH(index, array) \
    for(int index = 0, max_##index = ArraySize((array)); \
        index < max_##index; \
        index++)
```

### 6. Organize Includes

```mql5
// 1. Standard library includes
#include <Trade/Trade.mqh>
#include <Arrays/ArrayObj.mqh>

// 2. Custom includes
#include "MyConstants.mqh"
#include "MyHelpers.mqh"

// 3. Project-specific includes
#include "Trading/Strategy.mqh"
#include "Indicators/Custom.mqh"
```

## See Also

- [variables.md](variables.md) - Variable declarations and constants
- [function.md](function.md) - Function definitions
- [oop.md](oop.md) - Classes and object-oriented programming
- [basics.md](basics.md) - Language fundamentals
- [runtime.md](runtime.md) - Program execution and compilation

**Official Documentation:** [MQL5 Preprocessor](https://www.mql5.com/en/docs/basis/preprosessor)
