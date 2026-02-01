# Language Basics

**Source:** https://www.mql5.com/en/docs/basis

The MetaQuotes Language 5 (MQL5) is an object-oriented high-level programming language intended for writing automated trading strategies, custom technical indicators for the analysis of various financial markets.

## Overview

MQL5 is based on the concept of the popular programming language C++. As compared to MQL4, the new language now has:

- Enumerations
- Structures
- Classes
- Event handling
- Increased number of embedded main types
- Easy interaction with other applications through DLL

MQL5 syntax is similar to the syntax of C++, and this makes it easy to translate into it programs from modern programming languages.

## Main Sections

### Syntax
- Comments
- Identifiers
- Operators

### Data Types
- Integers (char, short, int, long, uchar, ushort, uint, ulong)
- Logical (bool)
- Literals (ushort)
- Strings (string)
- Floating-point numbers (double, float)
- Color (color)
- Date and time (datetime)
- Enumerations (enum)
- Structures
- Classes

Basic data types are processed at different rates:
- **Integer data**: Processed at the fastest
- **Double precision data**: Uses special co-processor, processed slower than integers
- **String data**: Processed at the longest due to dynamic memory allocation/reallocation

### Operations and Expressions

Operation symbols include:
- Arithmetic: `+ - * / %`
- Logical: `&& ||`
- Assignment: `= += *=`

### Operators

| Operator | Description |
|----------|-------------|
| Compound operator `{}` | One or more operators enclosed in curly braces |
| Expression operator `;` | Any expression ending with semicolon |
| return operator | Terminates function and returns control to calling program |
| if-else conditional operator | Used for making choices |
| `?:` conditional operator | Simple analog of if-else |
| switch selection operator | Passes control based on expression value |
| while loop operator | Performs operator until expression becomes false |
| for loop operator | Performs operator until expression becomes false |
| do-while loop operator | Performs operator until expression becomes false (checks at end) |
| break operator | Terminates execution of nearest switch, while, do-while or for |
| continue operator | Passes control to beginning of nearest loop |
| `@` operator | Implements matrix multiplication |
| new operator | Creates object of appropriate size |
| delete operator | Deletes object created by new operator |

### Functions

A function definition structure:
```
function_header
  {
    instructions
  }
```

The function header includes:
- Return value type
- Name (identifier)
- Formal parameters (max 64)

Example:
```mql5
double linfunc(double a, double b)
{
    return (a + b);
}
```

Functions with default parameters:
```mql5
int somefunc(double a,
             double d=0.0001,
             int n=5,
             bool b=true,
             string s="passed string")
{
    Print("Required parameter a = ", a);
    return(0);
}
```

**Important**: If any parameter has a default value, all subsequent parameters must also have default values.

### Variables

Variables can be:
- Local variables
- Global variables
- Input parameters
- Automatic variables
- Static variables

### Classes and Structures

MQL5 supports:
- Encapsulation and type extensibility
- Inheritance
- Polymorphism
- Overloading
- Virtual functions

### Object-Oriented Programming

OOP components in MQL5:
1. **Encapsulation**: Combines internal implementation details with externally accessible functions
2. **Inheritance**: Allows obtaining derivative types from already defined data types
3. **Polymorphism**: Allows treating objects of different types through common interface
4. **Virtual Functions**: Enable runtime binding

### Preprocessor

Preprocessor directives:
- `#define` - Macro definitions
- `#property` - Program properties
- `#include` - File inclusion
- `#import` - Import functions from DLL
- `#ifdef`, `#ifndef`, `#endif` - Conditional compilation

### Memory Management

MQL5 provides automatic memory management for objects created with `new`. Use `delete` to free explicitly allocated objects.

## See Also

- [MQL5 Reference - Language Basics](https://www.mql5.com/en/docs/basis)
- [Data Types](https://www.mql5.com/en/docs/basis/types)
- [Operations and Expressions](https://www.mql5.com/en/docs/basis/operations)
- [Operators](https://www.mql5.com/en/docs/basis/operators)
- [Functions](https://www.mql5.com/en/docs/basis/function)
- [Object-Oriented Programming](https://www.mql5.com/en/docs/basis/oop)
