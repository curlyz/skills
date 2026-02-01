---
title: Operations and Expressions
source: https://www.mql5.com/en/docs/basis/operations
fetched: 2025-02-01
description: Complete reference of MQL5 operations including arithmetic, logical, bitwise, and assignment operations
---

# Operations and Expressions

## Table of Contents

1. [Overview](#overview)
2. [Arithmetic Operations](#arithmetic-operations)
3. [Assignment Operations](#assignment-operations)
4. [Relational Operations](#relational-operations)
5. [Boolean Operations](#boolean-operations)
6. [Bitwise Operations](#bitwise-operations)
7. [Other Operations](#other-operations)
8. [Operation Precedence](#operation-precedence)
9. [See Also](#see-also)

## Overview

Operations are symbols that tell the compiler to perform specific mathematical or logical manipulations. In MQL5, operations work with operands (variables, constants, or expressions) to produce results.

**Operation Categories:**

| Category | Operations |
|----------|------------|
| Arithmetic | `+`, `-`, `*`, `/`, `%`, unary `-` |
| Assignment | `=`, `+=`, `-=`, `*=`, `/=`, `%=`, `|=`, `&=`, `^=`, `<<=`, `>>=` |
| Relational | `==`, `!=`, `<`, `>`, `<=`, `>=` |
| Boolean | `&&`, `\|\|`, `!` |
| Bitwise | `&`, `\|`, `^`, `~`, `<<`, `>>` |
| Other | `?:`, `[]`, `()`, `->`, `.`, `::`, `,` |

## Arithmetic Operations

Perform mathematical calculations on numeric operands.

```mql5
// Basic arithmetic
int a = 10, b = 3;
int sum = a + b;        // 13 (addition)
int diff = a - b;       // 7 (subtraction)
int prod = a * b;       // 30 (multiplication)
int quot = a / b;       // 3 (integer division)
int rem = a % b;        // 1 (modulo/remainder)
double div = a / b;     // 3.3333... (floating-point division)

// Unary minus
int x = 10;
int neg = -x;           // -10

// Floating-point operations
double price1 = 1.1000;
double price2 = 1.1050;
double spread = price2 - price1;  // 0.0050

// Practical example: Calculate position size
double accountBalance = 10000;
double riskPercent = 2.0;
double riskAmount = accountBalance * (riskPercent / 100.0);  // 200.0

// Calculate profit
double openPrice = 1.1000;
double closePrice = 1.1050;
double lots = 0.1;
double profit = (closePrice - openPrice) * lots * 100000;  // 50.0

// Modulo for alternating behavior
for(int i = 0; i < 10; i++) {
    if(i % 2 == 0) {
        Print("Even: ", i);
    } else {
        Print("Odd: ", i);
    }
}

// Division by zero handling
double Divide(int a, int b) {
    if(b == 0) {
        Print("Error: Division by zero");
        return 0;
    }
    return (double)a / b;
}
```

## Assignment Operations

Store values in variables, often with combined operations.

```mql5
// Simple assignment
int x = 10;
string symbol = "EURUSD";
double price = 1.1000;

// Compound assignments
int a = 10;
a += 5;    // a = a + 5;  Result: 15
a -= 3;    // a = a - 3;  Result: 12
a *= 2;    // a = a * 2;  Result: 24
a /= 4;    // a = a / 4;  Result: 6
a %= 4;    // a = a % 4;  Result: 2

// Bitwise compound assignments
int flags = 0;
flags |= 0x01;     // Set bit 0
flags &= 0xFE;     // Clear bit 0
flags ^= 0xFF;     // Toggle all bits
flags <<= 2;       // Left shift by 2
flags >>= 1;       // Right shift by 1

// Practical example: Updating price levels
double upperBand = 1.1000;
double increment = 0.0010;
upperBand += increment;  // 1.1010

// Accumulating values
double sum = 0;
for(int i = 0; i < 10; i++) {
    sum += Close[i];  // Sum closing prices
}
double average = sum / 10;

// Chained assignment
int a, b, c;
a = b = c = 10;  // All set to 10
```

## Relational Operations

Compare two values and return a boolean result.

```mql5
// Equality and inequality
int a = 10, b = 20;
bool eq = (a == b);   // false (equal)
bool ne = (a != b);   // true (not equal)

// Less than / greater than
bool lt = (a < b);    // true (less than)
bool gt = (a > b);    // false (greater than)
bool le = (a <= b);   // true (less or equal)
bool ge = (a >= b);   // false (greater or equal)

// Practical examples
double price = 1.1000;
double upperLevel = 1.1050;
double lowerLevel = 1.0950;

// Price comparison
if(price > upperLevel) {
    Print("Price above upper level");
} else if(price < lowerLevel) {
    Print("Price below lower level");
} else {
    Print("Price within range");
}

// Comparing doubles with tolerance
bool AreEqual(double a, double b, double epsilon = 0.0001) {
    return MathAbs(a - b) < epsilon;
}

// Using in trading
if(Ask >= upperBand) {
    // Check additional conditions
    if(rsi < 70) {
        OpenPosition(ORDER_TYPE_SELL);
    }
}

// String comparison
string str1 = "EURUSD";
string str2 = "GBPUSD";
if(str1 == str2) {
    Print("Same symbol");
}
```

## Boolean Operations

Perform logical operations on boolean values.

```mql5
// Logical AND (both must be true)
bool a = true, b = false;
bool andResult = a && b;  // false

// Logical OR (at least one must be true)
bool orResult = a || b;   // true

// Logical NOT (inverts value)
bool notResult = !a;      // false

// Practical examples
bool bullSignal = (close > open);
bool rsiOK = (rsi > 30 && rsi < 70);
bool volumeOK = (volume > averageVolume);

// Multiple conditions
if(bullSignal && rsiOK && volumeOK) {
    Print("Strong buy signal");
    OpenPosition(ORDER_TYPE_BUY);
}

// Either/or condition
if(price > upperBand || rsi > 70) {
    Print("Overbought condition");
}

// Negation
if(!IsPositionOpen()) {
    OpenPosition(ORDER_TYPE_BUY);
}

// Short-circuit evaluation
// If first condition is false, second is not evaluated
if(ptr != NULL && ptr.GetValue() > 0) {
    // Safe: ptr checked before use
}

// Practical trading example
bool IsValidSignal() {
    bool trendOK = (close > ma200);
    bool momentumOK = (rsi > 50 && rsi < 70);
    bool volumeOK = (volume > maVolume);

    return trendOK && momentumOK && volumeOK;
}

// Complex condition
bool ShouldTrade() {
    return (IsNewBar() &&
            !IsTradingAllowed() &&
            AccountFreeMarginCheck(Symbol(), OP_BUY, lots) > 0);
}
```

## Bitwise Operations

Manipulate individual bits of integer values.

```mql5
// Bitwise AND
int a = 5, b = 3;  // Binary: 101 & 011
int andResult = a & b;   // 1 (001)

// Bitwise OR
int orResult = a | b;    // 7 (111)

// Bitwise XOR (exclusive OR)
int xorResult = a ^ b;   // 6 (110)

// Bitwise NOT (complement)
int notResult = ~a;      // -6 (inverts all bits)

// Left shift (multiply by 2^n)
int a = 5;
int leftShift = a << 2;  // 20 (5 * 4)

// Right shift (divide by 2^n)
int rightShift = a >> 1; // 2 (5 / 2)

// Practical example: Flag management
enum ENUM_FLAGS {
    FLAG_BUY_SIGNAL = 1,    // 0001
    FLAG_SELL_SIGNAL = 2,   // 0010
    FLAG_TREND_UP = 4,      // 0100
    FLAG_TREND_DOWN = 8     // 1000
};

int flags = 0;

// Set flags
flags |= FLAG_BUY_SIGNAL;   // Set buy flag
flags |= FLAG_TREND_UP;     // Set trend flag

// Check flags
bool hasBuySignal = (flags & FLAG_BUY_SIGNAL) != 0;
bool hasTrendUp = (flags & FLAG_TREND_UP) != 0;

// Clear flags
flags &= ~FLAG_BUY_SIGNAL;  // Clear buy flag

// Toggle flags
flags ^= FLAG_TREND_UP;     // Toggle trend flag

// Practical example: Color manipulation
color rgb = 0xFF0000;  // Red
int red = (rgb >> 16) & 0xFF;   // Extract red component
int green = (rgb >> 8) & 0xFF;  // Extract green component
int blue = rgb & 0xFF;          // Extract blue component

// Combine components
color newColor = (red << 16) | (green << 8) | blue;
```

## Other Operations

### Ternary Operator `?:`

Conditional expression that returns one of two values based on a condition.

```mql5
// Basic usage
int max = (a > b) ? a : b;

// Practical examples
string trend = (close > open) ? "bullish" : "bearish";
color candleColor = (close > open) ? clrGreen : clrRed;
double lotSize = (balance > 10000) ? 0.2 : 0.1;

// Nested ternary
int result = (x > 0) ? 1 : (x < 0) ? -1 : 0;

// In function calls
Print((profit > 0) ? "Profit" : "Loss", ": ", profit);
```

### Array Index `[]`

Access array elements.

```mql5
double prices[5] = {1.1, 1.2, 1.3, 1.4, 1.5};
double first = prices[0];      // 1.1
double last = prices[4];       // 1.5

// Dynamic array
double array[];
ArrayResize(array, 10);
array[0] = 1.1000;

// Multi-dimensional array
double matrix[3][3];
matrix[0][0] = 1.0;
matrix[1][1] = 2.0;
matrix[2][2] = 3.0;

// Practical example: Access indicator buffers
double rsiBuffer[];
int rsiHandle = iRSI(Symbol(), Period(), 14, PRICE_CLOSE);
CopyBuffer(rsiHandle, 0, 0, 10, rsiBuffer);
double currentRSI = rsiBuffer[0];
```

### Function Call `()`

Invoke functions with optional arguments.

```mql5
// No arguments
int bars = Bars();

// With arguments
double ma = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);

// Multiple arguments
double profit = OrderCalcProfit(ORDER_TYPE_BUY, Symbol(), 1.1000, 1.1050, 0.1);

// Chained function calls
double value = MathFloor(MathRandom() * 100);
```

### Member Access `.`, `->`

Access class/struct members.

```mql5
// Dot operator (object)
CTrade trade;
trade.SetExpertMagicNumber(12345);

// Arrow operator (pointer)
CTrade* tradePtr = new CTrade();
tradePtr->SetExpertMagicNumber(12345);
delete tradePtr;

// Practical example: Accessing account info
CAccountInfo accountInfo;
double balance = accountInfo.Balance();
double equity = accountInfo.Equity();

// Accessing struct members
MqlTradeRequest request;
request.action = TRADE_ACTION_DEAL;
request.symbol = Symbol();
request.volume = 0.1;
```

### Scope Resolution `::`

Access static class members or global scope.

```mql5
// Accessing static class member
class CMath {
public:
    static double PI;
};
double pi = CMath::PI;

// Practical example: Enum values
ENUM_ORDER_TYPE type = ORDER_TYPE_BUY;
```

### Comma Operator `,`

Evaluate multiple expressions left to right, returns value of rightmost.

```mql5
// In for loop
for(int i = 0, j = 10; i < j; i++, j--) {
    Print(i, " ", j);
}

// Multiple assignments (use with caution)
int a, b, c;
a = 1, b = 2, c = 3;  // All assigned
```

## Operation Precedence

Operations are evaluated in order of precedence (highest to lowest):

| Priority | Operation | Associativity |
|----------|-----------|---------------|
| 1 | `()` `[]` | Left-to-right |
| 2 | `!` `~` `-` unary `++` `--` | Right-to-left |
| 3 | `*` `/` `%` | Left-to-right |
| 4 | `+` `-` | Left-to-right |
| 5 | `<<` `>>` | Left-to-right |
| 6 | `<` `<=` `>` `>=` | Left-to-right |
| 7 | `==` `!=` | Left-to-right |
| 8 | `&` | Left-to-right |
| 9 | `^` | Left-to-right |
| 10 | `\|` | Left-to-right |
| 11 | `&&` | Left-to-right |
| 12 | `\|\|` | Left-to-right |
| 13 | `?:` | Right-to-left |
| 14 | `=` `+=` `-=` etc. | Right-to-left |
| 15 | `,` | Left-to-right |

**Examples:**

```mql5
// Multiplication before addition
int result = 2 + 3 * 4;      // 14 (not 20)

// Parentheses override precedence
int result = (2 + 3) * 4;    // 20

// Relational before logical
bool result = a < b && c > d;  // (a < b) && (c > d)

// Complex expression
int x = 1 + 2 * 3 % 4;  // 1 + ((2 * 3) % 4) = 1 + 2 = 3

// Practical example
bool validSignal = (close > open) && (rsi > 30 && rsi < 70) && (volume > avgVolume);
```

## See Also

- [operators.md](operators.md) - Language operators (if, for, while, etc.)
- [types.md](types.md) - Data types and their properties
- [variables.md](variables.md) - Variable declarations and scope
- [math.md](math.md) - Mathematical functions
- [basics.md](basics.md) - Language fundamentals

**Official Documentation:** [MQL5 Operations](https://www.mql5.com/en/docs/basis/operations)
