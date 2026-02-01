---
title: Data Types
source: https://www.mql5.com/en/docs/basis/types
fetched: 2025-02-01
category: Language
---

# Data Types

## Table of Contents
- [Overview](#overview)
- [Basic Types](#basic-types)
- [Complex Types](#complex-types)
- [Type Categories](#type-categories)
- [Type Casting](#type-casting)
- [See Also](#see-also)

## Overview

Any program operates with data. Data can be of different types depending on their purposes. For example, integer data are used to access to array components. Price data belong to those of double precision with floating point.

Any program operates with data. Data can be of different types depending on their purposes. For example, integer data are used to access to array components. Price data belong to those of double precision with floating point. This is related to the fact that no special data type for price data is provided in MQL5.

Data of different types are processed with different rates. Integer data are processed at the fastest. To process the double precision data, a special co-processor is used. However, because of complexity of internal representation of data with floating point, they are processed slower than the integer ones.

String data are processed at the longest because of dynamic computer memory allocation/reallocation.

The basic data types are:

* integers (char, short, int, long, uchar, ushort, uint, ulong);

* logical (bool);

* literals (ushort);

* strings (string);

* floating-point numbers (double, float);

* color (color);

* date and time (datetime);

* enumerations (enum).

Complex data types are:

* structures;

* classes.

In terms of OOP complex data types are called abstract data types.

The color and datetime types make sense only to facilitate visualization and input of parameters defined from outside - from the table of Expert Advisor or custom indicator properties (the Inputs tab). Data of color and datetime types are represented as integers. Integer types and floating-point types are called arithmetic (numeric) types.

Only implicit type casting is used in expressions, unless the explicit casting is specified.

## Type Categories

### Integer Types
- char, short, int, long, uchar, ushort, uint, ulong

### Logical Types
- bool

### String Type
- string

### Floating-Point Types
- double, float

### Special Types
- color (RGB color representation)
- datetime (date and time)
- enumerations (enum)

### Complex Types
- structures
- classes

## See Also

- [Variables](variables.md) - Variable declarations
- [Operators](operators.md) - Type casting operations
- [Object-Oriented Programming](oop.md) - Classes and structures
- [Arrays](arrays.md) - Array types

**Official Documentation:** [MQL5 Data Types](https://www.mql5.com/en/docs/basis/types)