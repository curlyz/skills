---
title: Operators
source: https://www.mql5.com/en/docs/basis/operators
fetched: 2025-02-01
description: Complete reference of MQL5 operators including control flow, loops, and object management
---

# Operators

## Table of Contents

1. [Overview](#overview)
2. [Operator Precedence](#operator-precedence)
3. [Compound Operator](#compound-operator)
4. [Expression Operator](#expression-operator)
5. [Return Operator](#return-operator)
6. [Conditional Operators](#conditional-operators)
   - [if-else Operator](#if-else-operator)
   - [Ternary Operator ?](#ternary-operator-)
7. [Switch Operator](#switch-operator)
8. [Loop Operators](#loop-operators)
   - [while Loop](#while-loop)
   - [for Loop](#for-loop)
   - [do-while Loop](#do-while-loop)
9. [Jump Operators](#jump-operators)
   - [break Operator](#break-operator)
   - [continue Operator](#continue-operator)
10. [Object Operators](#object-operators)
    - [new Operator](#new-operator)
    - [delete Operator](#delete-operator)
11. [Matrix Operator](#matrix-operator)
12. [See Also](#see-also)

## Overview

Operators are language constructs that control the flow of execution in MQL5 programs. One operator can occupy one or more lines, and multiple operators can be located on the same line. Control flow operators (if, if-else, switch, while, for) can be nested within each other.

**Quick Reference:**

| Operator | Description |
|----------|-------------|
| `{}` | Compound operator (blocks) |
| `;` | Expression operator |
| `return` | Return from function |
| `if-else` | Conditional execution |
| `?:` | Ternary conditional |
| `switch` | Multi-way branch |
| `while` | Pre-test loop |
| `for` | Iteration loop |
| `do-while` | Post-test loop |
| `break` | Exit loop/switch |
| `continue` | Next iteration |
| `@` | Matrix multiplication |
| `new` | Create object |
| `delete` | Destroy object |

## Operator Precedence

Operators are evaluated in order of precedence (highest to lowest):

| Priority | Operator | Description | Associativity |
|----------|----------|-------------|---------------|
| 1 | `()` | Function call | Left-to-right |
| 1 | `[]` | Array element | Left-to-right |
| 2 | `!` | Logical NOT | Right-to-left |
| 2 | `~` | Bitwise NOT | Right-to-left |
| 2 | `-` | Unary minus | Right-to-left |
| 2 | `++` `--` | Increment/decrement | Right-to-left |
| 2 | `new` | Object creation | Right-to-left |
| 3 | `*` `/` `%` | Multiplicative | Left-to-right |
| 4 | `+` `-` | Additive | Left-to-right |
| 5 | `<<` `>>` | Bitwise shift | Left-to-right |
| 6 | `<` `<=` `>` `>=` | Relational | Left-to-right |
| 7 | `==` `!=` | Equality | Left-to-right |
| 8 | `&` | Bitwise AND | Left-to-right |
| 9 | `^` | Bitwise XOR | Left-to-right |
| 10 | `\|` | Bitwise OR | Left-to-right |
| 11 | `&&` | Logical AND | Left-to-right |
| 12 | `\|\|` | Logical OR | Left-to-right |
| 13 | `?:` | Ternary conditional | Right-to-left |
| 14 | `=` `+=` `-=` etc. | Assignment | Right-to-left |

## Compound Operator

The compound operator (block) groups multiple operators together using curly braces `{}`.

```mql5
// Simple block
{
    int x = 10;
    int y = 20;
    int sum = x + y;
}

// Block with local scope
if(condition) {
    int localVar = 5;  // Only visible within this block
    Print(localVar);
}

// Nested blocks
{
    int outer = 10;
    {
        int inner = 20;
        Print(outer + inner);  // Both visible here
    }
    // inner not visible here
}
```

**Usage Notes:**
- Blocks create new scope for variables
- Used with control flow statements
- Can be nested for complex logic

## Expression Operator

Any expression followed by a semicolon `;` is an expression operator.

```mql5
int x = 10;           // Declaration expression
x = x + 5;            // Assignment expression
Print(x);             // Function call expression
;                     // Empty operator (does nothing)

// Multiple expressions on one line (not recommended)
x = 1; y = 2; z = 3;  // Valid but less readable
```

## Return Operator

Terminates the current function and returns control to the calling program. Optionally returns a value.

```mql5
// Function returning a value
double CalculateProfit(double openPrice, double closePrice, double lots) {
    double profit = (closePrice - openPrice) * lots;
    return profit;  // Return value
}

// Function returning void
void LogMessage(string message) {
    Print(message);
    return;  // Optional explicit return
}

// Early return pattern
int Divide(int a, int b) {
    if(b == 0) {
        Print("Error: Division by zero");
        return 0;  // Early return
    }
    return a / b;
}

// Multiple return points
bool ValidateTrade(double price, double lots) {
    if(price <= 0) {
        Print("Invalid price");
        return false;
    }

    if(lots <= 0) {
        Print("Invalid lots");
        return false;
    }

    return true;  // All validations passed
}
```

## Conditional Operators

### if-else Operator

Used for conditional execution based on a boolean expression.

```mql5
// Simple if
if(price > 1.1000) {
    Print("Price is high");
}

// if-else
if(price > 1.1000) {
    Print("Price is high");
} else {
    Print("Price is normal");
}

// if-else if-else
if(price > 1.2000) {
    Print("Price very high");
} else if(price > 1.1000) {
    Print("Price moderately high");
} else {
    Print("Price normal");
}

// Nested conditions
if(bullishSignal) {
    if(rsi < 70) {
        Print("Strong buy signal");
    } else {
        Print("Buy but watch for reversal");
    }
}

// Compact single-line (no braces needed for single statement)
if(x > 0)
    Print("Positive");
else
    Print("Non-positive");

// Multiple statements require braces
if(x > 0) {
    Print("Positive");
    x++;  // Multiple statements
}

// Practical example: Trading decision
if(Ask > upperBand) {
    if(rsi < 70) {
        OpenPosition(ORDER_TYPE_SELL);
    } else {
        Print("Overbought condition, wait");
    }
} else if(Bid < lowerBand) {
    if(rsi > 30) {
        OpenPosition(ORDER_TYPE_BUY);
    } else {
        Print("Oversold condition, wait");
    }
}
```

### Ternary Operator `?:`

A compact form of if-else for simple conditional expressions.

```mql5
// Basic usage
int max = (a > b) ? a : b;

// In expressions
string message = (profit > 0) ? "Profit" : "Loss";

// Nested ternary (use with caution for readability)
int sign = (x > 0) ? 1 : (x < 0) ? -1 : 0;

// Function parameter
Print((price > open) ? "Bullish" : "Bearish");

// Assignment with condition
double lotSize = (accountBalance > 10000) ? 0.2 : 0.1;

// Practical examples
string trend = (close > open) ? "bullish" : "bearish";
color candleColor = (close > open) ? clrGreen : clrRed;
bool shouldTrade = (accountFreeMarginCheck(Symbol(), OP_BUY, lots) > 0) ? true : false;
```

## Switch Operator

Multi-way branch based on a single expression value.

```mql5
// Basic switch
int dayOfWeek = DayOfWeek();
switch(dayOfWeek) {
    case 0:
        Print("Sunday");
        break;
    case 1:
        Print("Monday");
        break;
    case 2:
        Print("Tuesday");
        break;
    default:
        Print("Other day");
        break;
}

// Multiple cases with same action
int month = Month();
switch(month) {
    case 12:
    case 1:
    case 2:
        Print("Winter");
        break;
    case 3:
    case 4:
    case 5:
        Print("Spring");
        break;
    case 6:
    case 7:
    case 8:
        Print("Summer");
        break;
    case 9:
    case 10:
    case 11:
        Print("Fall");
        break;
}

// Using enum with switch
enum ENUM_TRADE_STATE {
    TRADE_STATE_IDLE,
    TRADE_STATE_OPEN,
    TRADE_STATE_CLOSE,
    TRADE_STATE_ERROR
};

ENUM_TRADE_STATE state = TRADE_STATE_OPEN;

switch(state) {
    case TRADE_STATE_IDLE:
        // Handle idle state
        break;
    case TRADE_STATE_OPEN:
        // Handle open state
        break;
    case TRADE_STATE_CLOSE:
        // Handle close state
        break;
    case TRADE_STATE_ERROR:
        // Handle error state
        break;
}

// Practical example: Time-based trading
switch(TimeHour(TimeCurrent())) {
    case 0: case 1: case 2: case 3: case 4: case 5:
        Print("Market closed (Asian session)");
        break;
    case 6: case 7: case 8:
        Print("Asian session overlap");
        break;
    case 9: case 10: case 11: case 12:
        Print("European session");
        break;
    case 13: case 14: case 15: case 16:
        Print("US/European overlap");
        break;
    case 17: case 18: case 19: case 20:
        Print("US session");
        break;
    default:
        Print("Market closed");
        break;
}
```

**Important:** Always use `break` to prevent fall-through (unless intentional).

## Loop Operators

### while Loop

Pre-test loop: checks condition before each iteration.

```mql5
// Basic while loop
int i = 0;
while(i < 10) {
    Print("i = ", i);
    i++;
}

// While with condition
double price = SymbolInfoDouble(Symbol(), SYMBOL_BID);
while(price < 1.1000) {
    // Wait for price level
    Sleep(1000);
    price = SymbolInfoDouble(Symbol(), SYMBOL_BID);
}

// Infinite loop with break
while(true) {
    // Some processing
    if(stopCondition) {
        break;
    }
}

// Practical example: Find next signal
int bar = 0;
while(bar < Bars && !foundSignal) {
    if(CheckSignal(bar)) {
        foundSignal = true;
        break;
    }
    bar++;
}

// Array processing with while
int i = 0;
while(i < ArraySize(prices)) {
    if(prices[i] > 0) {
        ProcessPrice(prices[i]);
    }
    i++;
}
```

### for Loop

Iteration loop with initialization, condition, and increment.

```mql5
// Basic for loop
for(int i = 0; i < 10; i++) {
    Print("i = ", i);
}

// For loop with array
double prices[5] = {1.1, 1.2, 1.3, 1.4, 1.5};
for(int i = 0; i < ArraySize(prices); i++) {
    Print("Price[", i, "] = ", prices[i]);
}

// Multiple initializers
for(int i = 0, j = 10; i < j; i++, j--) {
    Print("i=", i, " j=", j);
}

// Omitted parts (while-like)
int k = 0;
for(; k < 10;) {
    Print(k);
    k++;
}

// Practical example: Calculate moving average
int maPeriod = 14;
double sum = 0;
for(int i = 0; i < maPeriod; i++) {
    sum += Close[i];
}
double ma = sum / maPeriod;

// Reverse iteration
for(int i = ArraySize(array) - 1; i >= 0; i--) {
    Print(array[i]);
}

// Nested loops for 2D array
for(int i = 0; i < rows; i++) {
    for(int j = 0; j < cols; j++) {
        Print(matrix[i][j]);
    }
}
```

### do-while Loop

Post-test loop: checks condition after each iteration. Body always executes at least once.

```mql5
// Basic do-while
int i = 0;
do {
    Print("i = ", i);
    i++;
} while(i < 10);

// Input validation pattern
int value;
do {
    value = GetInput();
} while(value < 0 || value > 100);

// At-least-once processing
bool success;
int retries = 0;
do {
    success = ProcessData();
    retries++;
} while(!success && retries < 3);

// Practical example: Wait for connection
bool connected = false;
int attempts = 0;
do {
    connected = TerminalInfoInteger(TERMINAL_CONNECTED);
    if(!connected) {
        Print("Waiting for connection... Attempt ", attempts + 1);
        Sleep(1000);
    }
    attempts++;
} while(!connected && attempts < 10);

// Menu-driven interface
int choice;
do {
    PrintMenu();
    choice = GetUserChoice();
    ProcessChoice(choice);
} while(choice != 0);
```

## Jump Operators

### break Operator

Exits the nearest enclosing loop or switch statement.

```mql5
// Break from for loop
for(int i = 0; i < 100; i++) {
    if(array[i] == target) {
        Print("Found at index ", i);
        break;  // Exit loop
    }
}

// Break from while
int i = 0;
while(i < 100) {
    if(error) {
        break;  // Exit loop
    }
    // Processing
    i++;
}

// Break from switch
switch(value) {
    case 1:
        // Do something
        break;  // Exit switch
    case 2:
        // Do something else
        break;
}

// Practical example: Search with break
bool FindValue(double& array[], double target) {
    for(int i = 0; i < ArraySize(array); i++) {
        if(array[i] == target) {
            Print("Found at index ", i);
            return true;
        }
        if(array[i] > target) {
            break;  // No need to continue (sorted array)
        }
    }
    return false;
}

// Break from nested loops
for(int i = 0; i < 10; i++) {
    for(int j = 0; j < 10; j++) {
        if(found) {
            break;  // Only exits inner loop
        }
    }
    if(found) {
        break;  // Exits outer loop
    }
}
```

### continue Operator

Skips to the next iteration of the nearest enclosing loop.

```mql5
// Skip even numbers
for(int i = 0; i < 10; i++) {
    if(i % 2 == 0) {
        continue;  // Skip even numbers
    }
    Print("Odd: ", i);
}

// Filter processing
for(int i = 0; i < ArraySize(prices); i++) {
    if(prices[i] <= 0) {
        continue;  // Skip invalid prices
    }
    // Process valid price
    ProcessPrice(prices[i]);
}

// While loop with continue
int i = 0;
while(i < 10) {
    i++;
    if(i == 5) {
        continue;  // Skip processing for i=5
    }
    Print(i);
}

// Practical example: Process only buy signals
for(int i = 0; i < totalSignals; i++) {
    if(signalType[i] != SIGNAL_BUY) {
        continue;  // Skip non-buy signals
    }

    // Process buy signal
    if(ValidateSignal(i)) {
        ExecuteTrade(i);
    }
}

// Process only specific time period
for(int i = 0; i < Bars; i++) {
    datetime time = iTime(Symbol(), Period(), i);
    int hour = TimeHour(time);

    // Skip outside trading hours
    if(hour < 9 || hour > 17) {
        continue;
    }

    // Process bar during trading hours
    AnalyzeBar(i);
}
```

## Object Operators

### new Operator

Creates a dynamic object and returns a descriptor (object pointer).

```mql5
// Create object
MyClass* obj = new MyClass();
if(obj != NULL) {
    obj.DoSomething();
}

// Create array of objects
MyClass* objects[10];
for(int i = 0; i < 10; i++) {
    objects[i] = new MyClass();
}

// Check for allocation failure
MyClass* obj = new MyClass();
if(CheckPointer(obj) == POINTER_INVALID) {
    Print("Failed to allocate memory");
    return;
}

// Create with constructor parameters
CTrade* trade = new CTrade();
if(trade != NULL) {
    trade.SetExpertMagicNumber(12345);
}

// Practical example: Trade object
#include <Trade/Trade.mqh>

CTrade* trade = new CTrade();
if(trade != NULL) {
    trade.SetExpertMagicNumber(12345);
    trade.SetDeviationInPoints(10);
    trade.SetTypeFilling(ORDER_FILLING_IOC);
}

// Clean up
delete trade;
```

### delete Operator

Destroys an object created by `new` and frees memory.

```mql5
// Delete single object
MyClass* obj = new MyClass();
obj.DoSomething();
delete obj;  // Free memory
obj = NULL;  // Avoid dangling pointer

// Delete array of objects
MyClass* objects[10];
for(int i = 0; i < 10; i++) {
    objects[i] = new MyClass();
}

// Clean up
for(int i = 0; i < 10; i++) {
    delete objects[i];
    objects[i] = NULL;
}

// Safe deletion pattern
void SafeDelete(MyClass*& obj) {
    if(CheckPointer(obj) != POINTER_INVALID) {
        delete obj;
        obj = NULL;
    }
}

// Usage
MyClass* obj = new MyClass();
SafeDelete(obj);

// Clean up in destructor
class CContainer {
private:
    MyClass* m_obj;

public:
    CContainer() {
        m_obj = new MyClass();
    }

    ~CContainer() {
        if(CheckPointer(m_obj) != POINTER_INVALID) {
            delete m_obj;
            m_obj = NULL;
        }
    }
};

// Practical example: RAII pattern
class CTradeManager {
private:
    CTrade* m_trade;

public:
    CTradeManager() {
        m_trade = new CTrade();
        if(m_trade != NULL) {
            m_trade.SetExpertMagicNumber(12345);
        }
    }

    ~CTradeManager() {
        if(CheckPointer(m_trade) != POINTER_INVALID) {
            delete m_trade;
            m_trade = NULL;
        }
    }

    bool OpenBuy(double lots) {
        if(m_trade == NULL) return false;
        return m_trade.Buy(lots);
    }
};

// Usage in EA
CTradeManager* tradeMgr = new CTradeManager();
tradeMgr.OpenBuy(0.1);
delete tradeMgr;
```

**Important:**
- Always `delete` objects created with `new`
- Set pointer to `NULL` after deletion
- Check `POINTER_INVALID` if allocation might fail
- Use destructors for automatic cleanup in classes

## Matrix Operator

The `@` operator implements matrix multiplication according to linear algebra rules.

```mql5
// Matrix multiplication
matrix a(2, 3);  // 2x3 matrix
matrix b(3, 2);  // 3x2 matrix
matrix c = a @ b;  // Result is 2x2 matrix

// Vector-matrix multiplication
vector v(3);      // Size 3 vector
matrix m(3, 3);   // 3x3 matrix
vector result = v @ m;  // Result is size 3 vector

// Scalar product of vectors
vector v1(5);
vector v2(5);
v1.Fill(1);
v2.Fill(2);
double scalar = v1 @ v2;  // Dot product = 10

// Practical example: Portfolio returns
// weights: 1x3 row vector
matrix weights(1, 3);
weights[0] = 0.5;  // 50% stock A
weights[1] = 0.3;  // 30% stock B
weights[2] = 0.2;  // 20% stock C

// returns: 3x1 column vector
matrix returns(3, 1);
returns[0] = 0.15;  // Stock A return 15%
returns[1] = 0.08;  // Stock B return 8%
returns[2] = 0.12;  // Stock C return 12%

// portfolioReturn: scalar
matrix portfolioReturn = weights @ returns;
Print("Portfolio return: ", portfolioReturn[0]);  // 12.3%

// Transformations: Rotate 3D points
matrix points(3, 100);      // 3x100 matrix (3D points)
// Fill points...

matrix rotation(3, 3);      // 3x3 rotation matrix
rotation.Fill(0);
rotation[0] = 1; rotation[4] = 1; rotation[8] = 1;  // Identity

matrix transformed = rotation @ points;  // 3x100 result

// Covariance matrix calculation
matrix data(100, 5);  // 100 observations, 5 variables
// Fill data with observations...

matrix centered = data - matrixMean(data);
matrix cov = centered.Transpose() @ centered / 100;
```

**Requirements:**
- Number of columns in left operand must equal number of rows in right operand
- Result dimensions: (rows of left) × (columns of right)
- Operands must be matrix or vector types
- Matrix multiplication is not commutative (A@B != B@A)

## See Also

- [operations.md](operations.md) - Operations and expressions
- [types.md](types.md) - Data types including matrices and vectors
- [variables.md](variables.md) - Variable declaration and scope
- [function.md](function.md) - Functions and return values
- [oop.md](oop.md) - Classes and object-oriented programming
- [matrix_and_vector_methods.md](matrix_and_vector_methods.md) - Matrix and vector methods

**Official Documentation:** [MQL5 Operators](https://www.mql5.com/en/docs/basis/operators)
