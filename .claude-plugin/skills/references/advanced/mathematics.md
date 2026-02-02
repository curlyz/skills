# Mathematics Functions

MQL5 provides a comprehensive set of mathematical and trigonometric functions for performing numerical operations. These functions can operate on scalar values and most can also be applied to matrices and vectors element-wise.

## Overview

Mathematical functions in MQL5 were originally designed to perform operations on scalar values. From build 3084 onward, most functions can be applied to matrices and vectors, performing element-wise operations.

### Functions Supporting Matrix/Vector Operations

The following math functions support element-wise processing on matrices and vectors:
- MathAbs, MathArccos, MathArcsin, MathArctan, MathCeil, MathCos, MathExp, MathFloor, MathLog, MathLog10, MathPow, MathRound, MathSin, MathSqrt, MathTan, MathExpm1, MathLog1p, MathArccosh, MathArcsinh, MathArctanh, MathCosh, MathSinh, MathTanh

For MathMod and MathPow, the second parameter can be either a scalar or a matrix/vector of appropriate size.

## Function Reference

### Trigonometric Functions

#### MathArccos
Returns the arc cosine of x in radians.

```cpp
double MathArccos(double value)
```

**Parameters:**
- `value` - Value in range [-1, 1]

**Return Value:**
- Arc cosine in radians in range [0, π]

**Notes:**
- Returns NaN if value is outside [-1, 1]

#### MathArcsin
Returns the arc sine of x in radians.

```cpp
double MathArcsin(double value)
```

**Parameters:**
- `value` - Value in range [-1, 1]

**Return Value:**
- Arc sine in radians in range [-π/2, π/2]

**Notes:**
- Returns NaN if value is outside [-1, 1]

#### MathArctan
Returns the arc tangent of x in radians.

```cpp
double MathArctan(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Arc tangent in radians in range [-π/2, π/2]

#### MathArctan2
Returns the angle whose tangent is the quotient of two specified numbers.

```cpp
double MathArctan2(double y, double x)
```

**Parameters:**
- `y` - Y coordinate
- `x` - X coordinate

**Return Value:**
- Angle in radians in range [-π, π]

#### MathCos
Returns the cosine of a number.

```cpp
double MathCos(double value)
```

**Parameters:**
- `value` - Angle in radians

**Return Value:**
- Cosine value in range [-1, 1]

#### MathSin
Returns the sine of a number.

```cpp
double MathSin(double value)
```

**Parameters:**
- `value` - Angle in radians

**Return Value:**
- Sine value in range [-1, 1]

#### MathTan
Returns the tangent of a number.

```cpp
double MathTan(double value)
```

**Parameters:**
- `value` - Angle in radians

**Return Value:**
- Tangent value

**Notes:**
- Returns NaN when cos(angle) = 0 (odd multiples of π/2)

### Hyperbolic Functions

#### MathCosh
Returns the hyperbolic cosine.

```cpp
double MathCosh(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Hyperbolic cosine (e^x + e^-x) / 2

#### MathSinh
Returns the hyperbolic sine.

```cpp
double MathSinh(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Hyperbolic sine (e^x - e^-x) / 2

#### MathTanh
Returns the hyperbolic tangent.

```cpp
double MathTanh(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Hyperbolic tangent in range (-1, 1)

#### MathArccosh
Returns the hyperbolic arc cosine.

```cpp
double MathArccosh(double value)
```

**Parameters:**
- `value` - Value >= 1

**Return Value:**
- Hyperbolic arc cosine

#### MathArcsinh
Returns the hyperbolic arc sine.

```cpp
double MathArcsinh(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Hyperbolic arc sine

#### MathArctanh
Returns the hyperbolic arc tangent.

```cpp
double MathArctanh(double value)
```

**Parameters:**
- `value` - Value in range (-1, 1)

**Return Value:**
- Hyperbolic arc tangent

**Notes:**
- Returns NaN if |value| >= 1

### Exponential and Logarithmic Functions

#### MathExp
Returns the exponent of a number.

```cpp
double MathExp(double value)
```

**Parameters:**
- `value` - Power to raise e to

**Return Value:**
- e raised to the specified power

**Notes:**
- Returns 0 for very negative values
- Returns INF for very large positive values

#### MathExpm1
Returns MathExp(x) - 1 with higher precision for small values.

```cpp
double MathExpm1(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- e^x - 1

**Notes:**
- More accurate than MathExp(x) - 1 for values near 0

#### MathLog
Returns the natural logarithm.

```cpp
double MathLog(double value)
```

**Parameters:**
- `value` - Positive number

**Return Value:**
- Natural logarithm (base e)

**Notes:**
- Returns NaN if value <= 0

#### MathLog10
Returns the base-10 logarithm.

```cpp
double MathLog10(double value)
```

**Parameters:**
- `value` - Positive number

**Return Value:**
- Logarithm base 10

**Notes:**
- Returns NaN if value <= 0

#### MathLog1p
Returns MathLog(1 + x) with higher precision for small values.

```cpp
double MathLog1p(double value)
```

**Parameters:**
- `value` - Value > -1

**Return Value:**
- Natural logarithm of (1 + x)

**Notes:**
- More accurate than MathLog(1 + x) for values near 0

### Power and Root Functions

#### MathPow
Raises the base to the specified power.

```cpp
double MathPow(double base, double exponent)
```

**Parameters:**
- `base` - Base number
- `exponent` - Exponent (can be scalar or matrix/vector)

**Return Value:**
- Base raised to exponent

**Notes:**
- Returns NaN if base is 0 and exponent is negative
- Returns NaN if base is negative and exponent is not an integer

#### MathSqrt
Returns the square root.

```cpp
double MathSqrt(double value)
```

**Parameters:**
- `value` - Non-negative number

**Return Value:**
- Square root

**Notes:**
- Returns NaN if value is negative

### Rounding Functions

#### MathCeil
Returns the integer closest from above.

```cpp
double MathCeil(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Smallest integer greater than or equal to value

#### MathFloor
Returns the integer closest from below.

```cpp
double MathFloor(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Largest integer less than or equal to value

#### MathRound
Rounds to the nearest integer.

```cpp
double MathRound(double value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Value rounded to nearest integer
- Half-way cases are rounded away from zero

### Comparison Functions

#### MathMax
Returns the maximum of two values.

```cpp
double MathMax(double value1, double value2)
float MathMax(float value1, float value2)
long MathMax(long value1, long value2)
int MathMax(int value1, int value2)
```

**Parameters:**
- `value1`, `value2` - Values to compare

**Return Value:**
- The larger of the two values

#### MathMin
Returns the minimum of two values.

```cpp
double MathMin(double value1, double value2)
float MathMin(float value1, float value2)
long MathMin(long value1, long value2)
int MathMin(int value1, int value2)
```

**Parameters:**
- `value1`, `value2` - Values to compare

**Return Value:**
- The smaller of the two values

#### MathMod
Returns the real remainder after division.

```cpp
double MathMod(double dividend, double divisor)
```

**Parameters:**
- `dividend` - Number to be divided
- `divisor` - Number to divide by (can be scalar or matrix/vector)

**Return Value:**
- Remainder of dividend/divisor

**Notes:**
- Sign of result is the same as sign of dividend

### Other Functions

#### MathAbs
Returns the absolute value.

```cpp
double MathAbs(double value)
float MathAbs(float value)
long MathAbs(long value)
int MathAbs(int value)
```

**Parameters:**
- `value` - Any numeric value

**Return Value:**
- Absolute (non-negative) value

#### MathRand
Returns a pseudorandom integer.

```cpp
int MathRand()
```

**Return Value:**
- Pseudorandom integer in range [0, 32767]

**Notes:**
- Use MathSrand to seed the generator
- Default seed is 1

#### MathSrand
Sets the starting point for pseudorandom generation.

```cpp
void MathSrand(int seed)
```

**Parameters:**
- `seed` - Seed value for random number generator

**Notes:**
- Call before using MathRand for reproducible sequences

#### MathIsValidNumber
Checks if a number is valid.

```cpp
bool MathIsValidNumber(double value)
```

**Parameters:**
- `value` - Value to check

**Return Value:**
- true if value is a valid number (not NaN or INF)
- false if value is NaN or infinite

#### MathClassify
Returns the type of a real number.

```cpp
int MathClassify(double value)
```

**Parameters:**
- `value` - Value to classify

**Return Value:**
- Classification code indicating:
  - Normal number
  - Zero
  - Infinity (positive/negative)
  - NaN (quiet/signaling)

#### MathSwap
Changes byte order in ushort/uint/ulong values.

```cpp
ushort MathSwap(ushort value)
uint MathSwap(uint value)
ulong MathSwap(ulong value)
```

**Parameters:**
- `value` - Value to swap bytes

**Return Value:**
- Value with bytes in reversed order

**Notes:**
- Useful for converting between little-endian and big-endian

## Matrix and Vector Examples

### Element-wise Square Root
```cpp
matrix a = {{1, 4}, {9, 16}};
Print("matrix a=\n", a);
a = MathSqrt(a);
Print("MatrSqrt(a)=\n", a);
/*
Output:
matrix a=
[[1,4]
 [9,16]]
MatrSqrt(a)=
[[1,2]
 [3,4]]
*/
```

### Standard Deviation Calculation
```cpp
vector r(10, ArrayRandom);  // Random numbers 0 to 1
double avr = r.Mean();      // Mean value
vector d = r - avr;         // Deviations from mean
vector s2 = MathPow(d, 2);  // Squared deviations
double sum = s2.Sum();      // Sum of squared deviations
double std = MathSqrt(sum / r.Size());  // Standard deviation
Print("std(r)=", std);
Print("r.Std()=", r.Std());
```

## Performance Considerations

1. **Element-wise operations**: Math functions applied to matrices/vectors operate on all elements automatically
2. **Vectorization**: Matrix operations are internally optimized for performance
3. **Precision**: `double` types provide ~15-17 decimal digits of precision
4. **Range checking**: Many functions return NaN for out-of-range inputs

## Numerical Accuracy

### Precision Notes
- Trigonometric functions use double precision internally
- MathExpm1 and MathLog1p provide better accuracy for small values
- Rounding functions follow "round half away from zero" rule
- NaN (Not a Number) propagates through most operations

### Special Values
- `NaN`: Result of invalid operations (0/0, sqrt(-1), etc.)
- `INF`: Result of overflow (division by zero, exp of large number)
- `DBL_MIN`, `DBL_MAX`: Smallest/largest positive normalized values

## See Also

- [Matrix and Vector Methods](matrix_and_vector_methods.md)
- [Operations](operations.md)
- [MQL5 Documentation](https://www.mql5.com/en/docs/math)
