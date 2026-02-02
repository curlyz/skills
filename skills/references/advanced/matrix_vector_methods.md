# Matrix and Vector Methods - Additional Reference

This document provides additional details and advanced usage patterns for matrix and vector operations in MQL5, complementing the main [Matrix and Vector Methods](matrix_and_vector_methods.md) reference.

## Advanced Topics

### Complex Numbers

MQL5 supports complex matrices and vectors through `matrixc` and `vectorc` types:

```cpp
// Complex matrix declaration
matrixc cm(2, 2);
cm[0][0] = complex(1, 2);  // 1 + 2i
cm[0][1] = complex(3, 4);  // 3 + 4i
cm[1][0] = complex(5, 6);  // 5 + 6i
cm[1][1] = complex(7, 8);  // 7 + 8i

// Conjugate transpose
matrixc cm_conj = cm.TransposeConjugate();

// Element access
complex val = cm[0][1];
double real_part = val.real;
double imag_part = val.imag;
```

### Template Notations

MQL5 supports template-style notations for matrices and vectors:

```cpp
// Template declarations
matrix<double> m_double;   // Same as: matrix m_double;
matrix<float> m_float;     // Same as: matrixf m_float;
vector<double> v_double;   // Same as: vector v_double;
vector<float> v_float;     // Same as: vectorf v_float;

// Useful in template functions
template<typename T>
void ProcessMatrix(matrix<T>& mat)
{
    // Works with both double and float matrices
    ulong rows = mat.Rows();
    ulong cols = mat.Cols();
    // ... processing logic
}
```

## Performance Optimization

### Memory Management

Matrices and vectors use dynamic memory allocation:

```cpp
// Pre-allocate for better performance
matrix m(1000, 1000);  // Allocate once

// Resize is efficient (reuses memory when possible)
m.Resize(2000, 2000);

// Copy creates new allocation
matrix m_copy = m.Copy();

// Assign transfers ownership when possible
matrix m_assign;
m_assign = m;  // May copy or move depending on context
```

### Vectorization

Element-wise operations are automatically vectorized:

```cpp
matrix a(1000, 1000);
matrix b(1000, 1000);
a.Random(-10, 10);
b.Random(-10, 10);

// This is internally optimized
matrix c = a + b;  // Vectorized addition
c = MathSqrt(c);   // Vectorized square root
```

### Batch Operations

Use matrix operations instead of loops when possible:

```cpp
// SLOW: Element-wise loop
matrix result(1000, 1000);
for(ulong i = 0; i < 1000; i++)
{
    for(ulong j = 0; j < 1000; j++)
    {
        result[i][j] = MathSqrt(a[i][j]);
    }
}

// FAST: Vectorized operation
result = MathSqrt(a);
```

## Numerical Accuracy

### Precision Considerations

```cpp
// Float vs Double precision
matrixf mf(10, 10);
matrix md(10, 10);

mf.Random(-1, 1);
md.Assign(mf);  // Automatic type casting

// Float has ~7 decimal digits
// Double has ~15-17 decimal digits
```

### Rounding Errors

```cpp
// Floating point comparison
matrix a = {{1.0, 2.0}, {3.0, 4.0}};
matrix b = a * 0.1;
b = b * 10.0;

// DON'T: Direct comparison
// if(a == b)  // May fail due to rounding

// DO: Use tolerance
int diff = a.Compare(b, 1e-10);
if(diff == 0)
    Print("Matrices are equal within tolerance");
```

### Condition Number Analysis

```cpp
matrix A(100, 100);
A.Random(-10, 10);

// Check condition number
double cond = A.Cond(NORM_L1);

if(cond < 100)
    Print("Well-conditioned matrix");
else if(cond < 10000)
    Print("Moderately conditioned matrix");
else
    Print("Ill-conditioned matrix - results may be inaccurate");

// Use SVD for ill-conditioned systems
if(cond > 1000)
{
    matrix U, V;
    vector s;
    if(A.SVD(U, V, s))
    {
        double min_sv = s.Min();
        Print("Smallest singular value: ", min_sv);
    }
}
```

## Practical Applications

### Moving Average Calculation

```cpp
// Calculate moving average using matrices
int period = 20;
vector prices(100);
prices.Random(100, 200);  // Simulated prices

matrix ma_matrix(100 - period + 1, period);
for(int i = 0; i < 100 - period + 1; i++)
{
    for(int j = 0; j < period; j++)
    {
        ma_matrix[i][j] = prices[i + j];
    }
}

vector ma = ma_matrix.Mean(1);  // Mean across rows
```

### Correlation Matrix

```cpp
// Create correlation matrix from price data
matrix price_data(100, 5);  // 100 bars, 5 symbols
price_data.Random(100, 200);

// Calculate returns (first differences)
matrix returns = price_data;
for(ulong i = 1; i < returns.Rows(); i++)
{
    for(ulong j = 0; j < returns.Cols(); j++)
    {
        returns[i][j] = (price_data[i][j] - price_data[i-1][j]) /
                        price_data[i-1][j];
    }
}

// Remove first row (no return for first bar)
returns = returns.Row(1, returns.Rows() - 1);

// Correlation matrix
matrix corr = returns.CorrCoef();
Print("Correlation matrix:\n", corr);
```

### Linear Regression

```cpp
// Simple linear regression: y = a*x + b
vector x(100);
vector y(100);
x.Arange(0, 100, 1);
y = 2.5 * x + 10;  // True relationship: a=2.5, b=10

// Add noise
vector noise(100);
noise.Random(-5, 5);
y = y + noise;

// Solve using least squares
// [x 1] * [a b]^T = y
matrix A(100, 2);
A.Col(x, 0);
A.Col(vector::Ones(100), 1);

vector coeffs = A.LstSq(y);
Print("Slope (a): ", coeffs[0]);  // Should be ~2.5
Print("Intercept (b): ", coeffs[1]);  // Should be ~10
```

### Principal Component Analysis (PCA)

```cpp
// PCA using SVD
matrix data(100, 5);  // 100 samples, 5 features
data.Random(-10, 10);

// Center the data (subtract mean)
vector means = data.Mean(0);
for(ulong i = 0; i < data.Rows(); i++)
{
    for(ulong j = 0; j < data.Cols(); j++)
    {
        data[i][j] -= means[j];
    }
}

// Perform SVD
matrix U, V;
vector s;
if(data.SVD(U, V, s))
{
    // Principal components are columns of V
    // Explained variance is proportional to singular values squared
    vector explained_variance = MathPow(s, 2);
    explained_variance = explained_variance / explained_variance.Sum();

    Print("Explained variance ratio:\n", explained_variance);
}
```

## Machine Learning Integration

### Neural Network Layer

```cpp
// Simple neural network layer
class NeuralLayer
{
private:
    matrix weights;
    vector biases;
    ENUM_ACTIVATION_FUNCTION activation;

public:
    NeuralLayer(int input_size, int output_size,
                ENUM_ACTIVATION_FUNCTION act)
    {
        weights.Init(output_size, input_size);
        weights.Random(-0.1, 0.1);
        biases.Init(output_size);
        biases.Random(-0.1, 0.1);
        activation = act;
    }

    matrix Forward(const matrix& input)
    {
        // output = input * weights^T + biases
        matrix output = input.MatMul(weights.Transpose());

        // Add biases to each row
        for(ulong i = 0; i < output.Rows(); i++)
        {
            vector row = output.Row(i);
            output.Row(row + biases, i);
        }

        // Apply activation
        matrix activated;
        output.Activation(activated, activation);
        return activated;
    }
};
```

### Loss Calculation

```cpp
// Calculate loss and gradients
matrix predictions(100, 1);
matrix targets(100, 1);

predictions.Random(0, 1);
targets.Random(0, 1);

// Mean Squared Error
double mse_loss = predictions.Loss(targets, LOSS_MSE);
Print("MSE Loss: ", mse_loss);

// Binary Cross-Entropy
double bce_loss = predictions.Loss(targets, LOSS_BCE);
Print("BCE Loss: ", bce_loss);
```

## Debugging and Validation

### Matrix Inspection

```cpp
matrix m(5, 5);
m.Random(-10, 10);

// Print dimensions
Print("Rows: ", m.Rows());
Print("Cols: ", m.Cols());

// Check for NaN
ulong nan_count = m.HasNan();
if(nan_count > 0)
    Print("Warning: Matrix contains ", nan_count, " NaN values");

// Print statistics
Print("Min: ", m.Min());
Print("Max: ", m.Max());
Print("Mean: ", m.Mean());
Print("Std: ", m.Std());
```

### Validation Checks

```cpp
bool IsValidMatrix(const matrix& m)
{
    // Check for NaN or INF
    if(m.HasNan() > 0)
        return false;

    // Check condition number
    double cond = m.Cond(NORM_L1);
    if(cond > 1e12)
    {
        Print("Warning: Very high condition number");
        return false;
    }

    // Check rank
    int rank = m.Rank();
    int min_dim = (int)MathMin(m.Rows(), m.Cols());
    if(rank < min_dim)
    {
        Print("Warning: Matrix is rank-deficient");
        return false;
    }

    return true;
}
```

## Interoperability

### DLL Export

Matrices and vectors can be passed to DLL functions:

```cpp
// In MQL5
#import "my_library.dll"
void ProcessMatrix(const matrix& m, matrix& result);
#import

matrix input(10, 10);
input.Random(-10, 10);
matrix output;
ProcessMatrix(input, output);
```

### File I/O

```cpp
// Save matrix to CSV file
int file_handle = FileOpen("matrix.csv", FILE_WRITE|FILE_CSV);
if(file_handle != INVALID_HANDLE)
{
    for(ulong i = 0; i < m.Rows(); i++)
    {
        for(ulong j = 0; j < m.Cols(); j++)
        {
            FileWrite(file_handle, m[i][j]);
        }
        FileWrite(file_handle);  // New line
    }
    FileClose(file_handle);
}

// Load matrix from CSV file
file_handle = FileOpen("matrix.csv", FILE_READ|FILE_CSV);
if(file_handle != INVALID_HANDLE)
{
    ulong rows = 0;
    while(!FileIsEnding(file_handle))
    {
        string line = FileReadString(file_handle);
        // Parse and load...
        rows++;
    }
    FileClose(file_handle);
}
```

## Best Practices Summary

1. **Use appropriate types**: `matrix` for double precision, `matrixf` for float
2. **Pre-allocate memory**: Declare size upfront when known
3. **Avoid loops**: Use built-in operations instead of element-wise loops
4. **Check condition numbers**: Before solving linear systems
5. **Use tolerance**: For floating-point comparisons
6. **Validate inputs**: Check for NaN, INF, and dimension mismatches
7. **Profile performance**: Use GetTickCount() to measure execution time
8. **Handle edge cases**: Empty matrices, singular matrices, etc.

## Common Pitfalls

### Dimension Mismatches

```cpp
// ERROR: Matrix multiplication dimension mismatch
matrix A(2, 3);
matrix B(4, 5);
matrix C = A.MatMul(B);  // ERROR: 3 != 4

// CORRECT: Check dimensions
if(A.Cols() == B.Rows())
    matrix C = A.MatMul(B);
else
    Print("Dimension mismatch");
```

### Singular Matrices

```cpp
// ERROR: Trying to invert singular matrix
matrix singular(2, 2);
singular = {{1, 2}, {2, 4}};  // Singular (det = 0)
matrix inv = singular.Inv();  // May return garbage

// CORRECT: Check determinant first
if(MathAbs(singular.Det()) > 1e-10)
    matrix inv = singular.Inv();
else
    matrix pinv = singular.PInv();  // Use pseudo-inverse
```

### Memory Issues

```cpp
// WARNING: Large matrices
matrix huge(10000, 10000);  // ~800MB for double

// BETTER: Process in chunks
int chunk_size = 1000;
for(int i = 0; i < 10000; i += chunk_size)
{
    int end = MathMin(i + chunk_size, 10000);
    matrix chunk = matrix.Row(i, end - i);
    // Process chunk...
}
```

## See Also

- [Matrix and Vector Methods](matrix_and_vector_methods.md)
- [Operations](operations.md)
- [Mathematics Functions](mathematics.md)
- [MQL5 Documentation](https://www.mql5.com/en/docs/basis/types/matrix_vector)
