# MQL5 Language Basics - Comprehensive Reference

## Overview

MQL5 is an object-oriented high-level programming language developed by MetaQuotes based on C++. It's specifically designed for creating automated trading strategies, custom technical indicators, and other trading applications for the MetaTrader 5 platform.

### Key Characteristics
- **Based on C++**: Syntax is very similar to C++ with trading-specific features
- **Object-Oriented**: Supports classes, structures, enumerations, and inheritance
- **Event-Driven**: Designed for handling trading events and market data
- **Five Application Types**: Expert Advisors, Custom Indicators, Scripts, Services, Libraries
- **No Memory Management**: Automatic memory allocation and deallocation
- **Built-in Libraries**: Standard library for trading operations and ALGLIB for numerical analysis

---

## 1. Syntax

### Language Similarities to C++
MQL5 syntax is very similar to the C++ programming language with the following exceptions:

### Features Not Supported
- **No address arithmetic** - Pointer arithmetic is not available
- **No goto operator** - Unstructured flow control is disabled
- **No anonymous enumeration** - Enumerations must be named
- **No multiple inheritance** - Classes can only inherit from one base class

### Basic Syntax Elements

#### Comments
```cpp
// Single line comment

/*
 * Multi-line comment
 * Can span multiple lines
 */
```

#### Identifiers
- Must begin with a letter or underscore
- Can contain letters, digits, and underscores
- Cannot contain spaces or special characters
- Case-sensitive (e.g., `MyVariable` and `myvariable` are different)

#### Keywords
```cpp
// Type keywords
bool, char, uchar, int, uint, long, ulong, float, double, string, void

// Control flow
if, else, switch, case, default, for, while, do, continue, break, return

// Object-oriented
class, struct, enum, this, new, delete, virtual, override, final

// Storage specifiers
const, static, extern, inline

// Other
true, false, NULL, input, in, out, inout, property
```

### Basic Structure
```cpp
// Include directives
#include <Trade\Trade.mqh>
#include <stdlib.mqh>

// Namespace usage
using namespace std;

// Class definition
class MyExpertAdvisor
{
private:
    // Private members
    double m_profit;

public:
    // Constructor
    MyExpertAdvisor();

    // Methods
    void OnTick();
    double CalculateProfit();
};
```

---

## 2. Data Types

### Built-in Data Types

#### Integer Types
| Type | Size | Range | Description |
|------|------|-------|-------------|
| `char` | 1 byte | -128 to 127 | Signed character |
| `uchar` | 1 byte | 0 to 255 | Unsigned character |
| `short` | 2 bytes | -32,768 to 32,767 | Short integer |
| `ushort` | 2 bytes | 0 to 65,535 | Unsigned short integer |
| `int` | 4 bytes | -2,147,483,648 to 2,147,483,647 | Integer |
| `uint` | 4 bytes | 0 to 4,294,967,295 | Unsigned integer |
| `long` | 8 bytes | -9,223,372,036,854,775,808 to 9,223,372,036,854,775,807 | Long integer |
| `ulong` | 8 bytes | 0 to 18,446,744,073,709,551,615 | Unsigned long integer |

#### Floating-Point Types
| Type | Size | Precision | Description |
|------|------|-----------|-------------|
| `float` | 4 bytes | 7 decimal places | Single precision floating point |
| `double` | 8 bytes | 15 decimal places | Double precision floating point |

#### Boolean Type
- `bool` - True/false values (1 byte)
  - `true` = 1
  - `false` = 0

#### String Type
- `string` - Variable-length character strings
- Maximum length: 2,147,483,647 characters
- Uses UTF-8 encoding

#### Void Type
- `void` - Used to indicate no return value or no type

### Complex Types

#### Enumerations
```cpp
enum OrderType
{
    ORDER_TYPE_BUY = 0,      // Buy order
    ORDER_TYPE_SELL = 1,     // Sell order
    ORDER_TYPE_BUY_LIMIT = 2, // Buy limit order
    ORDER_TYPE_SELL_LIMIT = 3, // Sell limit order
    ORDER_TYPE_BUY_STOP = 4,  // Buy stop order
    ORDER_TYPE_SELL_STOP = 5  // Sell stop order
};

// Usage
OrderType orderType = ORDER_TYPE_BUY;
```

#### Structures
```cpp
struct TradeInfo
{
    double price;
    double volume;
    datetime time;
    string symbol;
    int magic;
};

// Usage
TradeInfo trade;
trade.price = 1.2345;
trade.volume = 0.1;
```

#### Classes
```cpp
class TradePosition
{
private:
    ulong m_id;           // Position ID
    string m_symbol;      // Symbol name
    double m_volume;      // Volume
    double m_open_price;  // Open price

public:
    // Constructor
    TradePosition(ulong id, string symbol, double volume, double price);

    // Methods
    ulong ID() const { return m_id; }
    string Symbol() const { return m_symbol; }
    double Volume() const { return m_volume; }
    double OpenPrice() const { return m_open_price; }

    // Modifiers
    void SetVolume(double volume) { m_volume = volume; }
};
```

---

## 3. Variables

### Variable Declaration

#### Basic Declaration
```cpp
int counter;
string message = "Hello World";
double price = 1.2345;
bool isActive = true;
```

#### Multiple Declaration
```cpp
int x = 0, y = 1, z = 2;
double a, b, c = 3.14;
```

#### Initialization Types
```cpp
// Default initialization
int uninitialized;  // Contains garbage value

// Direct initialization
int value = 100;

// Copy initialization
int copy = value;

// Value initialization
int zero = int();  // Initializes to 0
```

### Variable Scope

#### Local Variables
```cpp
void MyFunction()
{
    int localVar = 10;  // Only visible within this function
    // ...
}
```

#### Global Variables
```cpp
// Visible to all functions
int globalVar = 100;

void AnotherFunction()
{
    // Can access globalVar
}
```

#### Class Members
```cpp
class MyClass
{
private:
    int memberVar;  // Class member variable

public:
    void SetVar(int value) { memberVar = value; }
};
```

### Variable Storage Classes

#### Automatic Variables (default)
```cpp
void autoFunction()
{
    auto int temp = 100;  // Automatic storage (default)
}
```

#### Static Variables
```cpp
void counterFunction()
{
    static int callCount = 0;  // Retains value between calls
    callCount++;
    Print("Function called ", callCount, " times");
}
```

#### External Variables
```cpp
// File1.mqh
extern int globalCounter;

// File2.mqh
extern int globalCounter = 0;
```

### Input Parameters
```cpp
// Special input variables for EAs and indicators
input group "General Parameters"
input double LotSize = 0.1;           // Lot size
input int StopLoss = 100;              // Stop loss in points
input int TakeProfit = 200;           // Take profit in points
input int MagicNumber = 12345;        // Magic number
input bool Enabled = true;            // Enable/disable

// Usage in expert advisor
void OnTick()
{
    if (Enabled)
    {
        // Trading logic using input parameters
    }
}
```

---

## 4. Operators

### Arithmetic Operators
| Operator | Description | Example | Result |
|----------|-------------|---------|--------|
| `+` | Addition | `a + b` | Sum of a and b |
| `-` | Subtraction | `a - b` | Difference between a and b |
| `*` | Multiplication | `a * b` | Product of a and b |
| `/` | Division | `a / b` | Quotient of a and b |
| `%` | Modulo | `a % b` | Remainder of a divided by b |
| `++` | Increment | `a++` | a + 1 |
| `--` | Decrement | `a--` | a - 1 |

```cpp
int x = 10, y = 3;
double result;

result = x / y;      // 3.333... (floating point division)
result = x / 4.0;   // 2.5 (floating point division)
result = x % y;      // 1 (remainder)
```

### Comparison Operators
| Operator | Description | Example | Result |
|----------|-------------|---------|--------|
| `==` | Equal to | `a == b` | true if equal |
| `!=` | Not equal to | `a != b` | true if not equal |
| `>` | Greater than | `a > b` | true if a > b |
| `<` | Less than | `a < b` | true if a < b |
| `>=` | Greater than or equal | `a >= b` | true if a >= b |
| `<=` | Less than or equal | `a <= b` | true if a <= b |

```cpp
int a = 5, b = 5;
bool result;

result = (a == b);   // true
result = (a != b);   // false
result = (a > 3);    // true
```

### Logical Operators
| Operator | Description | Example | Result |
|----------|-------------|---------|--------|
| `&&` | Logical AND | `a && b` | true if both true |
| `||` | Logical OR | `a || b` | true if either true |
| `!` | Logical NOT | `!a` | true if a is false |

```cpp
bool a = true, b = false;
bool result;

result = (a && b);   // false
result = (a || b);   // true
result = (!a);      // false
```

### Assignment Operators
| Operator | Description | Example | Equivalent to |
|----------|-------------|---------|---------------|
| `=` | Assignment | `a = b` | a = b |
| `+=` | Addition assignment | `a += b` | a = a + b |
| `-=` | Subtraction assignment | `a -= b` | a = a - b |
| `*=` | Multiplication assignment | `a *= b` | a = a * b |
| `/=` | Division assignment | `a /= b` | a = a / b |
| `%=` | Modulo assignment | `a %= b` | a = a % b |

```cpp
int x = 10;
x += 5;  // x = 15
x *= 2;  // x = 30
```

### Bitwise Operators
| Operator | Description | Example |
|----------|-------------|---------|
| `&` | Bitwise AND | `a & b` |
| `|` | Bitwise OR | `a | b` |
| `^` | Bitwise XOR | `a ^ b` |
| `~` | Bitwise NOT | `~a` |
| `<<` | Left shift | `a << n` |
| `>>` | Right shift | `a >> n` |

```cpp
int a = 5;  // 101 in binary
int b = 3;  // 011 in binary
int result;

result = a & b;  // 1 (001 in binary)
result = a | b;  // 7 (111 in binary)
```

### Member Access Operators
| Operator | Description | Example |
|----------|-------------|---------|
| `.` | Member access | `object.member` |
| `->` | Pointer member access | `pointer->member` |
| `::` | Scope resolution | `Class::member` |
| `[]` | Array indexing | `array[index]` |

```cpp
class MyClass
{
public:
    int member;
};

MyClass obj;
obj.member = 10;  // Using . operator

MyClass* ptr = &obj;
ptr->member = 20; // Using -> operator
```

---

## 5. Operations and Expressions

### Expression Types

#### Arithmetic Expressions
```cpp
int a = 10, b = 5, c;
c = a + b * 2;      // 20 (multiplication first)
c = (a + b) * 2;    // 30 (parentheses first)
c = a++ * b;        // 50 (a is incremented after multiplication)
```

#### Logical Expressions
```cpp
bool x = true, y = false, z;
z = x && !y;         // true
z = (x || y) && z;   // false
```

#### Conditional Expressions
```cpp
int a = 5, b = 10;
int max = (a > b) ? a : b;  // 10
```

### Operator Precedence

| Precedence | Operators | Description |
|------------|-----------|-------------|
| Highest | `()` `[]` `.` `->` `++` `--` | Function calls, array access, member access |
| 1 | `!` `~` `++` `--` `(type)` `*` `&` `sizeof` | Unary operators |
| 2 | `*` `/` `%` | Multiplication, division, modulo |
| 3 | `+` `-` | Addition, subtraction |
| 4 | `<<` `>>` | Bitwise shift |
| 5 | `<` `<=` `>` `>=` | Comparison |
| 6 | `==` `!=` | Equality comparison |
| 7 | `&` | Bitwise AND |
| 8 | `^` | Bitwise XOR |
| 9 | `|` | Bitwise OR |
| 10 | `&&` | Logical AND |
| 11 | `||` | Logical OR |
| 12 | `?:` | Conditional operator |
| 13 | `=` `+=` `-=` `*=` `/=` `%=` `&=` `^=` `|=` `<<=` `>>=` | Assignment |
| Lowest | `,` | Comma operator |

### Type Conversions

#### Implicit Conversion
```cpp
int a = 5;
double b = a;       // Implicit conversion: 5.0
double c = 2.5;
int d = c;          // Implicit truncation: 2
```

#### Explicit Conversion
```cpp
double price = 1.2345;
int intPrice = (int)price;     // 1
double roundedPrice = MathRound(price);  // 1.0
```

#### Casting Functions
```cpp
// Numeric casting
int val = (int)3.14;           // 3
double dbl = (double)100;      // 100.0

// String conversion
string numStr = "123";
int num = (int)StringToInteger(numStr);
```

---

## 6. Functions

### Function Declaration and Definition

#### Basic Function
```cpp
// Function declaration
int CalculateSum(int a, int b);

// Function definition
int CalculateSum(int a, int b)
{
    return a + b;
}
```

#### Function with Multiple Parameters
```cpp
double CalculateAverage(double values[], int size)
{
    double sum = 0.0;
    for (int i = 0; i < size; i++)
    {
        sum += values[i];
    }
    return sum / size;
}
```

#### Function with Default Parameters
```cpp
string CreateMessage(string text, int level = 0)
{
    string prefix = "";
    if (level == 1) prefix = "[INFO] ";
    else if (level == 2) prefix = "[WARNING] ";
    else if (level == 3) prefix = "[ERROR] ";

    return prefix + text;
}
```

### Function Types

#### Return Types
```cpp
// Returning values
int GetInteger() { return 42; }
double GetDouble() { return 3.14; }
string GetString() { return "Hello"; }
bool GetBoolean() { return true; }

// Void functions (no return value)
void PrintMessage(string message)
{
    Print(message);
}
```

#### Parameter Types
```cpp
// Input parameters (default)
void ProcessValue(int value);

// Reference parameters (modifies original)
void ModifyValue(int& value)
{
    value *= 2;
}

// Constant reference parameters
void ProcessLargeArray(const double& array[])
{
    // Can read but not modify
}
```

### Special Functions in MQL5

#### Event Handlers
```cpp
// Tick event handler
void OnTick()
{
    // Code executed on every tick
}

// Timer event handler
void OnTimer()
{
    // Code executed on timer events
}

// Chart event handler
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
    // Code executed on chart events
}

// Custom event handler
void OnStart()
{
    // Initial execution when EA starts
}
```

#### Library Functions
```cpp
// Include library
#include <Trade\Trade.mqh>

// Trade functions
CTrade trade;

void BuySymbol(double volume, double price)
{
    trade.Buy(volume, _Symbol);
}

void SellSymbol(double volume, double price)
{
    trade.Sell(volume, _Symbol);
}
```

### Function Overloading

#### Multiple Functions with Same Name
```cpp
// Function overloading based on parameters
int Add(int a, int b) { return a + b; }
double Add(double a, double b) { return a + b; }
string Add(string a, string b) { return a + b; }

// Usage
int sum1 = Add(5, 3);           // 8
double sum2 = Add(2.5, 3.5);    // 6.0
string sum3 = Add("Hello", " World"); // "Hello World"
```

### Recursive Functions
```cpp
// Factorial calculation
long Factorial(int n)
{
    if (n <= 1) return 1;
    return n * Factorial(n - 1);
}

// Fibonacci sequence
long Fibonacci(int n)
{
    if (n <= 1) return n;
    return Fibonacci(n - 1) + Fibonacci(n - 2);
}
```

---

## 7. Object-Oriented Programming (OOP)

### Classes and Objects

#### Class Definition
```cpp
class TradingStrategy
{
private:
    string m_symbol;           // Trading symbol
    double m_lotSize;          // Lot size
    int m_magicNumber;        // Magic number
    bool m_enabled;           // Strategy enabled/disabled

public:
    // Constructor
    TradingStrategy(string symbol, double lotSize, int magicNumber)
    {
        m_symbol = symbol;
        m_lotSize = lotSize;
        m_magicNumber = magicNumber;
        m_enabled = true;
    }

    // Destructor
    ~TradingStrategy()
    {
        // Cleanup code
    }

    // Accessors (getters)
    string Symbol() const { return m_symbol; }
    double LotSize() const { return m_lotSize; }
    bool IsEnabled() const { return m_enabled; }

    // Mutators (setters)
    void SetLotSize(double lotSize) { m_lotSize = lotSize; }
    void SetEnabled(bool enabled) { m_enabled = enabled; }

    // Methods
    void ExecuteSignal()
    {
        if (m_enabled)
        {
            // Execute trading logic
            Print("Executing signal for ", m_symbol);
        }
    }
};
```

#### Object Creation and Usage
```cpp
// Create object
TradingStrategy* strategy = new TradingStrategy("EURUSD", 0.1, 12345);

// Use object
strategy.ExecuteSignal();
strategy.SetLotSize(0.05);

// Delete object
delete strategy;
```

### Inheritance

#### Base and Derived Classes
```cpp
// Base class
class Indicator
{
protected:
    string m_name;
    int m_period;

public:
    Indicator(string name, int period)
    {
        m_name = name;
        m_period = period;
    }

    virtual void Calculate() = 0;  // Pure virtual function
    virtual string GetName() const { return m_name; }
};

// Derived class
class MovingAverage : public Indicator
{
private:
    double m_values[100];
    int m_current;

public:
    MovingAverage(int period) : Indicator("MA", period)
    {
        m_current = 0;
        ArrayInitialize(m_values, 0.0);
    }

    void AddValue(double value)
    {
        m_values[m_current] = value;
        m_current = (m_current + 1) % m_period;
    }

    void Calculate() override
    {
        // MA calculation logic
    }

    double GetAverage()
    {
        double sum = 0.0;
        for (int i = 0; i < m_period; i++)
        {
            sum += m_values[i];
        }
        return sum / m_period;
    }
};
```

### Polymorphism

#### Virtual Functions
```cpp
class BaseClass
{
public:
    virtual void ShowMessage()
    {
        Print("Base class message");
    }

    virtual ~BaseClass() {}
};

class DerivedClass : public BaseClass
{
public:
    void ShowMessage() override
    {
        Print("Derived class message");
    }
};

// Polymorphic usage
BaseClass* obj = new DerivedClass();
obj.ShowMessage();  // Calls derived class method
delete obj;
```

### Encapsulation

#### Access Specifiers
```cpp
class RiskManager
{
private:
    double m_maxRisk;      // Private member
    double m_currentRisk;   // Private member

public:
    // Public interface
    void SetMaxRisk(double risk)
    {
        if (risk >= 0 && risk <= 1.0)
        {
            m_maxRisk = risk;
        }
    }

    double GetMaxRisk() const
    {
        return m_maxRisk;
    }

    // Public method to calculate risk
    double CalculateRisk(double positionSize)
    {
        m_currentRisk = positionSize / AccountInfoDouble(ACCOUNT_BALANCE);
        return m_currentRisk;
    }

protected:
    // Protected member for derived classes
    double GetRiskRatio()
    {
        return m_currentRisk / m_maxRisk;
    }
};
```

### Abstract Classes and Interfaces

#### Abstract Class
```cpp
// Abstract base class
class Strategy
{
public:
    // Pure virtual functions
    virtual bool ShouldBuy() = 0;
    virtual bool ShouldSell() = 0;
    virtual void OnTradeEvent() = 0;

    // Common interface
    virtual string GetName() const = 0;
    virtual void SetEnabled(bool enabled) = 0;

    // Virtual destructor
    virtual ~Strategy() {}
};
```

#### Interface Implementation
```cpp
class MeanReversionStrategy : public Strategy
{
private:
    double m_price;
    double m_mean;
    double m_stdDev;
    bool m_enabled;

public:
    MeanReversionStrategy(double price, double mean, double stdDev)
        : m_price(price), m_mean(mean), m_stdDev(stdDev), m_enabled(true) {}

    // Implementation of pure virtual functions
    bool ShouldBuy() override
    {
        return m_enabled && m_price < m_mean - m_stdDev;
    }

    bool ShouldSell() override
    {
        return m_enabled && m_price > m_mean + m_stdDev;
    }

    void OnTradeEvent() override
    {
        // Handle trade events
    }

    string GetName() const override
    {
        return "MeanReversionStrategy";
    }

    void SetEnabled(bool enabled) override
    {
        m_enabled = enabled;
    }
};
```

### Static Members

#### Static Variables and Methods
```cpp
class TradeCounter
{
private:
    static int m_tradeCount;  // Static member shared by all instances
    int m_instanceCount;      // Instance member

public:
    TradeCounter()
    {
        m_instanceCount++;
        m_tradeCount++;
    }

    // Static method
    static int GetTotalTrades()
    {
        return m_tradeCount;
    }

    // Instance method
    int GetInstanceCount()
    {
        return m_instanceCount;
    }
};

// Initialize static member
int TradeCounter::m_tradeCount = 0;

// Usage
TradeCounter counter1;
TradeCounter counter2;
Print("Total trades: ", TradeCounter::GetTotalTrades());  // 2
```

---

## 8. Preprocessor

### Include Directives

#### Standard Library Includes
```cpp
#include <stdlib.mqh>           // Standard library functions
#include <math.mqh>             // Mathematical functions
#include <string.mqh>           // String manipulation
#include <time.mqh>             // Time functions
```

#### Custom Library Includes
```cpp
#include "mylib.mqh"            // Custom library in same directory
#include "..\..\include\utils.mqh"  // Relative path
```

### Define Directives

#### Constants
```cpp
#define PI 3.141592653589793
#define MAX_ORDERS 100
#define VERSION "1.0.0"
```

#### Macros
```cpp
// Simple macro
#define SQUARE(x) ((x) * (x))

// Conditional macro
#ifdef _DEBUG
    #define DEBUG_PRINT(msg) Print("DEBUG: ", msg)
#else
    #define DEBUG_PRINT(msg)
#endif

// Usage
int x = 5;
int x_squared = SQUARE(x);    // 25
DEBUG_PRINT("Processing tick");  // Only prints in debug mode
```

### Conditional Compilation

#### Directives
```cpp
// If/else/endif
#ifdef _DEBUG
    Print("Debug mode enabled");
#else
    Print("Release mode enabled");
#endif

// Ifndef
#ifndef MAX_ORDERS
    #define MAX_ORDERS 50
#endif

// If/elif/else
#ifdef _DEVELOPMENT
    input double DevParameter = 1.0;
#elif _TESTING
    input double TestParameter = 1.0;
#else
    input double LiveParameter = 1.0;
#endif

// Error directive
#if VERSION < "2.0"
    #error "Version 2.0 or higher required"
#endif
```

### Predefined Macros

#### MQL5-specific Macros
```cpp
// Platform information
__MQL5__              // Defined when compiling with MQL5
__MT4__               // Defined when compiling with MT4
__DATE__              // Current date (format: "MMM DD YYYY")
__TIME__              // Current time (format: "HH:MM:SS")
__DATETIME__          // Current date and time
__MQLBUILD__          // MQL build number
__MQLVERSION__        // MQL version number
```

#### Usage Examples
```cpp
#ifdef __MQL5__
    Print("Compiling for MQL5");
#else
    Print("Compiling for MT4");
#endif

Print("Compilation date: ", __DATE__);
Print("Time: ", __TIME__);
```

### Attribute Macros

#### Input Parameters
```cpp
// Special input attributes
input group "General Parameters"
input double LotSize = 0.1;
input int StopLoss = 100;
input int TakeProfit = 200;
input bool EnableNotifications = true;

input group "Advanced Parameters"
input string Comment = "My Expert Advisor";
input ulong MagicNumber = 12345;
input ENUM_TRADE_MODE TradeMode = TRADE_MODE_FULL;
```

#### Include Guards
```cpp
#ifndef MY_LIB_MQH
#define MY_LIB_MQH

// Library code here

#endif // MY_LIB_MQH
```

### Resource Inclusion

#### Include External Resources
```cpp
#include "Resources\Resources.mqh"  // Include compiled resources
```

---

## 9. Namespaces

### Basic Namespace Usage

#### Namespace Declaration
```cpp
// Simple namespace
namespace MyUtils
{
    int Add(int a, int b) { return a + b; }
    double Multiply(double a, double b) { return a * b; }
}
```

#### Using Namespace
```cpp
// Using directive
using namespace MyUtils;

// Usage without qualification
int sum = Add(5, 3);           // MyUtils::Add(5, 3)
double product = Multiply(2.0, 3.0);  // MyUtils::Multiply(2.0, 3.0)
```

#### Namespace Scope Resolution
```cpp
// Explicit namespace usage
int sum = MyUtils::Add(5, 3);   // Explicitly qualify

// Avoid using directive in headers
// Use explicit qualification instead
namespace MyUtils = ::MyUtils;  // Alias
```

### Multiple Namespaces

#### Nested Namespaces
```cpp
// Nested namespace
namespace Trading
{
    namespace Indicators
    {
        class MovingAverage
        {
        public:
            double Calculate(double values[], int size);
        };
    }

    namespace Strategies
    {
        class TrendFollowing
        {
        public:
            void Execute();
        };
    }
}

// Usage
Trading::Indicators::MovingAverage ma;
Trading::Strategies::TrendFollowing strategy;
```

### Using Declarations

#### Selective Using
```cpp
// Selective using declaration
using MyUtils::Add;
using MyUtils::Multiply;

// Only Add and Multiply are in scope
int sum = Add(5, 3);           // OK
double product = Multiply(2.0, 3.0);  // OK
// int diff = Subtract(5, 3);  // Error: Subtract not in scope
```

### Namespace Aliases

#### Short Names
```cpp
// Create namespace alias
namespace TI = Trading::Indicators;
namespace TS = Trading::Strategies;

// Usage with aliases
TI::MovingAverage ma;
TS::TrendFollowing strategy;
```

### Standard Namespace

#### Standard Library Namespace
```cpp
// Standard namespace
namespace std
{
    // Standard library functions
    void Print(string message);
    double MathSqrt(double value);
    datetime TimeCurrent();
}
```

### Anonymous Namespaces

#### File-scoped Namespaces
```cpp
// Anonymous namespace (file scope)
namespace
{
    // These symbols are only visible in this file
    int internalCounter = 0;
    bool IsInternalValid()
    {
        return internalCounter > 0;
    }
}

// Usage in same file
if (IsInternalValid())
{
    internalCounter++;
}
```

### Best Practices

#### Namespace Guidelines
```cpp
// Good practice: Use meaningful namespace names
namespace Trading
{
    namespace Strategies
    {
        namespace MeanReversion
        {
            class Strategy
            {
                // Implementation
            };
        }
    }
}

// Usage
Trading::Strategies::MeanReversion::Strategy strategy;
```

#### Avoid Name Conflicts
```cpp
// Different project components in different namespaces
namespace AlphaIndicators
{
    class MovingAverage;
}

namespace BetaStrategies
{
    class MovingAverage;  // Different class, same name
}
```

### Namespace and Inheritance

#### Namespaced Inheritance
```cpp
namespace Technical
{
    class Indicator
    {
    public:
        virtual void Calculate() = 0;
    };
}

namespace MovingAverages
{
    class EMA : public Technical::Indicator
    {
    public:
        void Calculate() override
        {
            // EMA calculation
        }
    };
}
```

---

## Cross-References

### Type System Cross-References
- **Variables** → **Types**: Variables must be declared with specific types (int, double, string, etc.)
- **Operators** → **Types**: Operators work with specific data types (arithmetic with numbers, logical with booleans)
- **Operations** → **Functions**: Operations can be implemented as function calls
- **OOP** → **Types**: Classes extend type system with custom types

### Function System Cross-References
- **Functions** → **Variables**: Functions use parameters and local variables
- **Functions** → **OOP**: Methods are functions within classes
- **Functions** → **Preprocessor**: Functions can be conditionally compiled

### Object-Oriented Cross-References
- **OOP** → **Types**: Classes, structures, and enumerations are user-defined types
- **OOP** → **Functions**: Methods are functions defined within classes
- **OOP** → **Variables**: Instance variables hold object state
- **OOP** → **Namespaces**: Classes can be organized in namespaces

### Preprocessor Cross-References
- **Preprocessor** → **Functions**: #include for function definitions, #define for macro functions
- **Preprocessor** → **Variables**: #define for constants
- **Preprocessor** → **Types**: #include for type definitions
- **Preprocessor** → **Namespaces**: Conditional compilation for different namespaces

---

## Deprecated Features

### MQL4 to MQL5 Migration

#### Deprecated MQL4 Features
- **Global variables** - Use input parameters or class members
- **Series arrays** - Use dynamic arrays or time series functions
- **Indicator buffers** - Use modern indicator structure
- **Global functions** - Use class methods or library functions
- **Magic numbers as global** - Use input parameters

### Migration Guidelines
```cpp
// MQL4 Style (deprecated)
extern int MagicNumber = 12345;
int ticket;

// MQL5 Style (modern)
input ulong MagicNumber = 12345;
CTrade trade;

void OnTick()
{
    // Modern trading functions
    trade.Buy(0.1, _Symbol);
}
```

---

## Best Practices

### Coding Standards
- Use meaningful variable and function names
- Follow consistent naming conventions
- Document code with comments
- Use version control for all changes
- Test thoroughly before deployment

### Performance Considerations
- Avoid unnecessary calculations in loops
- Use built-in functions when possible
- Minimize global variables
- Use arrays efficiently
- Cache frequently accessed data

### Security Practices
- Validate all input parameters
- Check for sufficient margin before trading
- Use proper error handling
- Log all trading decisions
- Implement risk management rules