---
title: Namespaces
source: https://www.mql5.com/en/docs/basis/namespace
category: Language
priority: CRITICAL
---

# Namespaces

## Table of Contents

- [Overview](#overview)
- [Basic Syntax](#basic-syntax)
- [Accessing Namespace Members](#accessing-namespace-members)
- [Using Namespaces to Avoid Conflicts](#using-namespaces-to-avoid-conflicts)
- [Splitting Namespaces Across Multiple Blocks](#splitting-namespaces-across-multiple-blocks)
- [Nested Namespaces](#nested-namespaces)
- [Global Namespace](#global-namespace)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [Limitations and Differences from C++](#limitations-and-differences-from-c)
- [See Also](#see-also)

## Overview

A **namespace** is a specially declared area within which various identifiers are defined: variables, functions, classes, etc. Namespaces allow you to:

- **Avoid naming conflicts** when using multiple libraries
- **Organize code logically** into groups
- **Control scope and visibility** of identifiers
- **Split the global namespace** into subspaces

All identifiers within a namespace are available to each other without additional specification. From outside the namespace, use the `::` operator (scope resolution operator) to access members.

### Why Use Namespaces?

1. **Prevent Symbol Conflicts**: When including multiple libraries that may have identically named functions or classes
2. **Logical Organization**: Group related functionality together
3. **Explicit Access**: Make it clear which library or module a function belongs to
4. **Encapsulation**: Control visibility of implementation details

## Basic Syntax

```mql5
namespace name_of_space
{
    // list of function, class and variable definitions
}
```

### Example: Creating a Namespace

```mql5
namespace ProjectData
{
    class DataManager
    {
    public:
        void LoadData() {}
    };

    void Func(DataManager& manager) {}
}

//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    // working with ProjectData namespace
    ProjectData::DataManager mgr;
    mgr.LoadData();
    ProjectData::Func(mgr);
}
```

## Accessing Namespace Members

From inside a namespace, all members are directly accessible:

```mql5
namespace MyNamespace
{
    int globalVariable = 100;

    void HelperFunction()
    {
        // Can access globalVariable directly
        Print(globalVariable);
    }
}
```

From outside a namespace, use the `::` operator:

```mql5
void OnStart()
{
    // Must use fully qualified name
    MyNamespace::HelperFunction();
    Print(MyNamespace::globalVariable);
}
```

## Using Namespaces to Avoid Conflicts

Namespaces are essential when working with multiple libraries that may have conflicting identifiers. Each library can be declared in its own namespace, allowing explicit access to necessary functions and classes.

### Example: Wrapping an Included File

Suppose you have a class `A` from `Sample.mqh`:

```mql5
//+------------------------------------------------------------------+
//| Sample.mqh                                                        |
//+------------------------------------------------------------------+
class A
{
public:
    A() { Print(__FUNCTION__); }
};
```

You want to use this class but already have your own `A` class. Wrap the included file in a namespace:

```mql5
//--- declare the first A class
class A
{
public:
    A() { Print(__FUNCTION__); }
};

//--- wrap the A class from Sample.mqh in Library namespace to avoid conflict
namespace Library
{
    #include <Sample.mqh>
}

//--- add yet another class to the Library namespace
namespace Library
{
    class B
    {
    public:
        B() { Print(__FUNCTION__); }
    };
}

//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    //--- use the A class from the global namespace
    A a1;

    //--- use the A and B classes from the Library namespace
    Library::A a2;
    Library::B b;
}

/*
Result:
   A::A
   Library::A::A
   Library::B::B
*/
```

## Splitting Namespaces Across Multiple Blocks

A namespace can be declared in several blocks in one or several files. The compiler combines all parts together during preprocessing, and the resulting namespace contains all members declared in all parts.

### Example: Extending a Namespace

```mql5
// First block
namespace MathUtils
{
    double Add(double a, double b) { return a + b; }
    double Subtract(double a, double b) { return a - b; }
}

// Second block - can be in the same file or a different file
namespace MathUtils
{
    double Multiply(double a, double b) { return a * b; }
    double Divide(double a, double b) { return (b != 0) ? a / b : 0; }
}

// Both blocks are now part of the same namespace
void OnStart()
{
    double result1 = MathUtils::Add(5.0, 3.0);
    double result2 = MathUtils::Multiply(4.0, 2.0);
}
```

## Nested Namespaces

Namespaces can be nested within other namespaces. A nested namespace has unlimited access to members of its parent space, but members of the parent space do not have unlimited access to the nested namespace.

### Example: Nested Namespace Structure

```mql5
namespace General
{
    int Func();

    namespace Details
    {
        int Counter;
        int Refresh() { return Func(); }  // Can access parent's Func()
    }

    int GetBars() { return iBars(Symbol(), Period()); };
    int Size(int i) { return Details::Counter; }  // Must use Details::
}

void OnStart()
{
    General::Details::Counter = 10;
    General::Refresh();
    Print(General::GetBars());
}
```

### Access Rules for Nested Namespaces

- **Child can access Parent**: Nested namespace can directly access parent members
- **Parent cannot access Child**: Parent namespace must use fully qualified name to access child members
- **Siblings can access each other**: Namespaces at the same level can access each other with qualification

## Global Namespace

If an identifier is not explicitly declared in a namespace, it is considered to be an implicit part of the **global namespace**. To explicitly reference the global namespace, use the scope resolution operator `::` without a name.

### Example: Distinguishing Global from Imported Functions

```mql5
#import "lib.dll"
    int Func();
#import

//+------------------------------------------------------------------+
//| Some function                                                     |
//+------------------------------------------------------------------+
int Func()
{
    return 0;
}

//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    //--- call the imported function (automatically placed in lib namespace)
    Print(lib::Func());

    //--- call our function from global namespace
    Print(::Func());
}
```

In this example, all functions imported from the DLL were included in the namespace of the same name (`lib`), allowing the compiler to clearly determine which function to call.

## Practical Examples

### Example 1: Organizing Trading Logic

```mql5
namespace RiskManagement
{
    double CalculateRisk(double accountBalance, double riskPercent)
    {
        return accountBalance * (riskPercent / 100.0);
    }

    double GetPositionSize(double riskAmount, double stopLossPips)
    {
        // Implementation
        return riskAmount / stopLossPips;
    }
}

namespace SignalGeneration
{
    enum SIGNAL_TYPE
    {
        SIGNAL_BUY,
        SIGNAL_SELL,
        SIGNAL_NONE
    };

    SIGNAL_TYPE CheckSignal()
    {
        // Signal logic
        return SIGNAL_NONE;
    }
}

void OnStart()
{
    double risk = RiskManagement::CalculateRisk(10000, 2.0);
    SignalGeneration::SIGNAL_TYPE signal = SignalGeneration::CheckSignal();
}
```

### Example 2: Utility Functions Namespace

```mql5
namespace Utils
{
    // String utilities
    string Trim(string s)
    {
        // Remove leading/trailing whitespace
        return s;
    }

    // Array utilities
    int ArraySizeSafe(const double &arr[])
    {
        if (ArraySize(arr) == 0)
            return 0;
        return ArraySize(arr);
    }

    // Price utilities
    bool IsValidPrice(double price)
    {
        return (price > 0);
    }
}

// Using utilities from the namespace
void OnStart()
{
    string text = "  hello  ";
    string trimmed = Utils::Trim(text);

    double prices[] = {1.0, 2.0, 3.0};
    int count = Utils::ArraySizeSafe(prices);
}
```

### Example 3: Preventing Indicator Name Conflicts

```mql5
// Your custom indicator class
class MovingAverage
{
public:
    double Calculate(int period) { return 0; }
};

// Wrap library indicator to avoid conflict
namespace LibraryIndicators
{
    #include <MovingAverage.mqh>
}

void OnStart()
{
    MovingAverage myMA;              // Your implementation
    LibraryIndicators::MovingAverage libMA;  // Library implementation
}
```

## Best Practices

### When to Use Namespaces vs Classes

**Use Namespaces for:**
- Groups of related functions that don't share state
- Utility functions and helper methods
- Organizing code from multiple libraries
- Preventing naming conflicts in large projects

**Use Classes for:**
- Objects that maintain internal state
- Data encapsulation with private/public access
- Inheritance and polymorphism
- Object-oriented design patterns

### Naming Conventions

1. **Use PascalCase** for namespace names: `RiskManagement`, `StringUtils`
2. **Keep names descriptive** but not excessively long
3. **Avoid abbreviations** unless widely recognized: `Utils` instead of `Ut`
4. **Use nouns** that describe the domain: `Trading`, `Indicators`, `Data`

### Namespace Organization

```mql5
// Good: Organized by domain
namespace Trading
{
    namespace Entry
    {
        void Buy();
        void Sell();
    }

    namespace Exit
    {
        void CloseAll();
        void ClosePartial();
    }
}

// Avoid: Too much nesting
namespace Trading
{
    namespace Systems
    {
        namespace Trend
        {
            namespace Entry
            {
                // Too deep!
            }
        }
    }
}
```

### Using Directives (Pros/Cons)

**Note**: MQL5 does not support the `using namespace` directive available in C++. You must always use the fully qualified name with `::`.

**Workaround**: If you frequently use a namespace, consider using type aliases or shorter namespace names:

```mql5
namespace RM = RiskManagement;  // If MQL5 adds namespace alias support
// Currently must use full name:
RiskManagement::CalculateRisk(...);
```

### File Organization

- One namespace can span multiple files
- Keep related functionality in the same namespace across files
- Use namespace to indicate the module/library source

## Limitations and Differences from C++

### MQL5 Limitations

1. **No `using namespace` directive**: Cannot import all names from a namespace at once
2. **No namespace aliases**: Cannot create shorter names for namespaces (unlike C++ `namespace X = LongNamespaceName;`)
3. **No anonymous namespaces**: All namespaces must have a name
4. **No `using` declarations for individual members**: Cannot bring a single name into scope

### Key Differences from C++ Include Files

| Feature | Include Files | Namespaces |
|---------|--------------|------------|
| **Purpose** | Include code from other files | Organize code and prevent conflicts |
| **Scope** | All included code is global | Creates isolated scope |
| **Name Conflicts** | Can cause conflicts | Prevents conflicts |
| **Usage** | `#include <file.mqh>` | `namespace Name { ... }` |
| **Access** | Direct (if global) | Must use `::` operator |

### Best Practice: Combine Both

```mql5
// Good: Use namespace to wrap includes
namespace ThirdPartyLibrary
{
    #include <Library.mqh>
}

// Now access with qualification
ThirdPartyLibrary::SomeFunction();
```

## See Also

- [Object-Oriented Programming](oop.md) - Classes and objects in MQL5
- [Functions](functions.md) - Function declarations and usage
- [Variables](variables.md) - Variable scope and lifetime
- [Preprocessor](preprocessor.md) - Include files and directives
- [Visibility Scope](scope.md) - Global, local, and namespace scope

---

**Last Updated**: 2025
**Source**: [MQL5 Documentation - Namespaces](https://www.mql5.com/en/docs/basis/namespace)
