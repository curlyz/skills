# Operations

MQL5 provides comprehensive mathematical operations that work with scalar values, matrices, and vectors. Most math functions support element-wise operations on matrices and vectors.

## Overview

Mathematical operations in MQL5 include:
- **Basic arithmetic**: Addition, subtraction, multiplication, division
- **Math functions**: Trigonometric, exponential, logarithmic, etc.
- **Matrix operations**: Linear algebra operations
- **Element-wise operations**: Applied to each element individually

## Element-wise Operations

Most math functions can be applied to matrices and vectors element-wise:

```cpp
matrix a = {{1, 4}, {9, 16}};
a = MathSqrt(a);
// Result: [[1, 2], [3, 4]]
```

### Supported Functions for Element-wise Operations

- MathAbs, MathArccos, MathArcsin, MathArctan, MathCeil
- MathCos, MathExp, MathFloor, MathLog, MathLog10
- MathPow, MathRound, MathSin, MathSqrt, MathTan
- MathExpm1, MathLog1p, MathArccosh, MathArcsinh
- MathArctanh, MathCosh, MathSinh, MathTanh

### Special Cases for MathMod and MathPow

For MathMod and MathPow, the second parameter can be:
- A scalar value
- A matrix/vector of appropriate size

```cpp
vector v = {1, 2, 3, 4};
matrix m = {{5, 6}, {7, 8}};

// Scalar second parameter
vector v_squared = MathPow(v, 2);     // Element-wise power

// Matrix/vector second parameter
matrix result = MathPow(m, v);        // v must match m dimensions
```

## Arithmetic Operations

### Addition and Subtraction

```cpp
// Scalar operations
double a = 5.0 + 3.0;
double b = 10.0 - 4.0;

// Matrix/Vector operations
matrix m1 = {{1, 2}, {3, 4}};
matrix m2 = {{5, 6}, {7, 8}};
matrix m_sum = m1 + m2;
matrix m_diff = m2 - m1;

// Scalar broadcasting
matrix m_scaled = m1 + 10.0;  // Add 10 to all elements
```

### Multiplication and Division

```cpp
// Element-wise multiplication (use *)
matrix m1 = {{1, 2}, {3, 4}};
matrix m2 = {{5, 6}, {7, 8}};
matrix m_elem = m1 * m2;  // Element-wise: [[5, 12], [21, 32]]

// Matrix multiplication (use MatMul)
matrix m_matmul = m1.MatMul(m2);  // Matrix product

// Scalar operations
matrix m_div = m1 / 2.0;  // Divide all elements by 2
matrix m_mult = m1 * 3.0;  // Multiply all elements by 3
```

## Comparison Operations

### Element-wise Comparison

```cpp
vector v1 = {1, 2, 3, 4};
vector v2 = {1, 2, 5, 4};

// Compare with tolerance
int mismatches = v1.Compare(v2, 1e-10);
Print("Mismatches: ", mismatches);  // Output: 1

// Compare by significant digits
int result = v1.CompareByDigits(v2, 5);

// Absolute equality check
bool equal = v1.CompareEqual(v2);  // false
```

### Min/Max Operations

```cpp
vector v = {3, 1, 4, 1, 5, 9, 2, 6};

// Find min/max values
double min_val = v.Min();  // 1.0
double max_val = v.Max();  // 9.0

// Find min/max indices
ulong min_idx = v.ArgMin();  // 1 (index of first 1)
ulong max_idx = v.ArgMax();  // 5 (index of 9)

// Matrix with axis
matrix m = {{1, 5, 3}, {9, 2, 6}};
vector row_max = m.Max(0);  // Max per column
vector col_max = m.Max(1);  // Max per row
```

## Statistical Operations

### Basic Statistics

```cpp
vector v = {1, 2, 3, 4, 5};

// Sum, mean, median
double sum = v.Sum();      // 15.0
double mean = v.Mean();    // 3.0
double median = v.Median(); // 3.0

// Variance and standard deviation
double variance = v.Var();  // 2.5
double stddev = v.Std();    // ~1.581

// Range
double ptp = v.Ptp();  // Peak-to-peak: 4.0 (5 - 1)
```

### Quantiles

```cpp
vector v = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

// Percentiles (0-100)
double p25 = v.Percentile(25);  // First quartile: ~3.25
double p50 = v.Percentile(50);  // Median: 5.5
double p75 = v.Percentile(75);  // Third quartile: ~7.75
double p90 = v.Percentile(90);  // 90th percentile: ~9.1

// Quantiles (0-1)
double q25 = v.Quantile(0.25);  // Same as Percentile(25)
double q50 = v.Quantile(0.50);  // Same as Percentile(50)
```

### Correlation and Covariance

```cpp
vector v1 = {1, 2, 3, 4, 5};
vector v2 = {2, 4, 6, 8, 10};

// Pearson correlation coefficient
double corr = v1.CorrCoef(v2);  // 1.0 (perfect positive correlation)

// Covariance matrix
matrix cov = v1.Cov(v2);  // 2x2 covariance matrix

// Cross-correlation
vector corr_result = v1.Correlate(v2, MODE_FULL);

// Convolution
vector conv_result = v1.Convolve(v2, MODE_FULL);
```

## Cumulative Operations

### CumSum and CumProd

```cpp
vector v = {1, 2, 3, 4, 5};

// Cumulative sum
vector cumsum = v.CumSum();
// Result: {1, 3, 6, 10, 15}

// Cumulative product
vector cumprod = v.CumProd();
// Result: {1, 2, 6, 24, 120}

// Matrix with axis
matrix m = {{1, 2}, {3, 4}, {5, 6}};
vector col_cumsum = m.CumSum(0);  // Cumulative sum per column
vector row_cumsum = m.CumSum(1);  // Cumulative sum per row
```

### Prod

```cpp
vector v = {1, 2, 3, 4, 5};

// Product of all elements
double prod = v.Prod();  // 120.0

// With initial value
double prod_init = v.Prod(2.0);  // 240.0

// Matrix with axis
matrix m = {{1, 2}, {3, 4}};
vector col_prod = m.Prod(0);  // Product per column: {3, 8}
vector row_prod = m.Prod(1);  // Product per row: {2, 12}
```

## Matrix Algebra Operations

### Matrix Multiplication

```cpp
matrix A = {{1, 2}, {3, 4}};  // 2x2 matrix
matrix B = {{5, 6}, {7, 8}};  // 2x2 matrix

// Matrix product
matrix C = A.MatMul(B);
// Result: [[19, 22], [43, 50]]

// Vector-matrix multiplication
vector v = {1, 2};
matrix D = {{1, 2, 3}, {4, 5, 6}};  // 2x3 matrix
vector result = D.MatMul(v);  // Error: dimensions don't match
vector result2 = v.MatMul(D);  // Works: 1x2 * 2x3 = 1x3
```

### Dot, Inner, and Outer Products

```cpp
vector v1 = {1, 2, 3};
vector v2 = {4, 5, 6};

// Dot product
double dot = v1.MatMul(v2);  // 32 (1*4 + 2*5 + 3*6)

// Matrix dot product
matrix m1 = {{1, 2}, {3, 4}};
matrix m2 = {{5, 6}, {7, 8}};
matrix dot_result = m1.Dot(m2);

// Inner product
matrix inner = m1.Inner(m2);

// Outer product
matrix outer = m1.Outer(m2);
```

### Matrix Power

```cpp
matrix A = {{1, 2}, {3, 4}};

// Raise to power
matrix A_squared = A.MatrixPower(2);   // A^2
matrix A_cubed = A.MatrixPower(3);     // A^3
```

### Kronecker Product

```cpp
matrix A = {{1, 2}, {3, 4}};
matrix B = {{0, 5}, {6, 7}};

matrix kron = A.Kron(B);
// Result: 4x4 Kronecker product
```

## Norm Operations

### Vector Norms

```cpp
vector v = {3, 4};

// L2 norm (Euclidean)
double l2_norm = v.Norm(NORM_L2);  // 5.0 (sqrt(3^2 + 4^2))

// L1 norm (sum of absolute values)
double l1_norm = v.Norm(NORM_L1);  // 7.0

// Infinity norm (max absolute value)
double inf_norm = v.Norm(NORM_INF);  // 4.0
```

### Matrix Norms

```cpp
matrix m = {{1, 2}, {3, 4}};

// Frobenius norm
double frob_norm = m.Norm(NORM_FROBENIUS);

// L1 norm (maximum absolute column sum)
double l1_norm = m.Norm(NORM_L1);

// Infinity norm (maximum absolute row sum)
double inf_norm = m.Norm(NORM_INF);
```

### Condition Number

```cpp
matrix A = {{1, 2}, {3, 4}};

// Condition number using different norms
double cond_frob = A.Cond(NORM_FROBENIUS);
double cond_l1 = A.Cond(NORM_L1);
double cond_inf = A.Cond(NORM_INF);

// High condition number indicates ill-conditioned matrix
if(cond_l1 > 1000)
    Print("Matrix is ill-conditioned");
```

## Clipping Operations

```cpp
vector v = {1, 5, 10, 15, 20};

// Clip values to range [5, 15]
v.Clip(5, 15);
// Result: {5, 5, 10, 15, 15}

// Matrix clipping
matrix m = {{1, 20}, {-5, 10}};
m.Clip(0, 10);
// Result: {{1, 10}, {0, 10}}
```

## Linear Algebra Operations

### Matrix Inversion

```cpp
matrix A = {{4, 7}, {2, 6}};

// Standard inverse
matrix A_inv = A.Inv();

// Moore-Penrose pseudo-inverse (for non-square or singular matrices)
matrix A_pinv = A.PInv();

// Verification: A * A_inv should be identity
matrix identity = A.MatMul(A_inv);
```

### Linear System Solving

```cpp
// Solve Ax = b
matrix A = {{4, 2}, {3, 1}};
vector b = {10, 7};

// Direct solve (for square, non-singular matrices)
vector x = A.Solve(b);
// Result: approximately {2, 1}

// Least squares (for non-square or rank-deficient matrices)
vector x_ls = A.LstSq(b);
```

### Matrix Decomposition

```cpp
matrix A(3, 3);
A.Random(-10, 10);

// Cholesky decomposition (for positive definite matrices)
matrix L;
if(A.Cholesky(L))
{
    Print("Cholesky L=\n", L);
    // Verification: A = L * L^T
}

// QR decomposition
matrix Q, R;
if(A.QR(Q, R))
{
    Print("Q=\n", Q);
    Print("R=\n", R);
    // Verification: A = Q * R
}

// LU decomposition
matrix L_lower, U_upper;
if(A.LU(L_lower, U_upper))
{
    // A = L * U
}

// LUP decomposition (with partial pivoting)
matrix L_lup, U_lup, P;
if(A.LUP(L_lup, U_lup, P))
{
    // P * A = L * U
}

// Singular value decomposition
matrix U, V;
vector singular_values;
if(A.SVD(U, V, singular_values))
{
    Print("Singular values: ", singular_values);
    // A = U * diag(singular_values) * V^T
}
```

### Eigenvalue Decomposition

```cpp
matrix A = {{2, -1}, {-1, 2}};

// Eigenvalues and eigenvectors
matrix eigen_vectors;
vector eigen_values;
if(A.Eig(eigen_vectors, eigen_values))
{
    Print("Eigenvalues: ", eigen_values);
    Print("Eigenvectors:\n", eigen_vectors);
}

// For Hermitian matrices (faster)
matrix H = {{2, 1}, {1, 2}};  // Symmetric/Hermitian
matrix H_eigen_vectors;
vector H_eigen_values;
if(H.EigH(H_eigen_vectors, H_eigen_values))
{
    Print("Hermitian eigenvalues: ", H_eigen_values);
}

// Eigenvalues only
vector vals;
if(A.EigVals(vals))
{
    Print("Eigenvalues only: ", vals);
}
```

## Special Matrix Operations

### Transpose Operations

```cpp
matrix A = {{1, 2, 3}, {4, 5, 6}};  // 2x3 matrix

// Standard transpose
matrix A_T = A.Transpose();  // 3x2 matrix
// Result: {{1, 4}, {2, 5}, {3, 6}}

// Conjugate transpose (for complex matrices)
matrixc Ac = {{complex(1,2), complex(3,4)}};
matrixc Ac_H = Ac.TransposeConjugate();
```

### Triangular Matrices

```cpp
matrix A = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};

// Lower triangular (including diagonal)
matrix lower = A.TriL();
// Result: {{1, 0, 0}, {4, 5, 0}, {7, 8, 9}}

// Upper triangular (including diagonal)
matrix upper = A.TriU();
// Result: {{1, 2, 3}, {0, 5, 6}, {0, 0, 9}}

// With diagonal offset
matrix lower2 = A.TriL(-1);  // Below first diagonal
matrix upper2 = A.TriU(1);   // Above first diagonal
```

### Diagonal Operations

```cpp
// Extract diagonal
matrix A = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
vector diag = A.Diag();  // {1, 5, 9}

// Create diagonal matrix from vector
vector v = {1, 2, 3};
matrix D = matrix::Diag(v);  // 3x3 diagonal matrix

// Extract off-diagonal
vector off_diag = A.Diag(1);  // {2, 6} (super-diagonal)
vector sub_diag = A.Diag(-1); // {4, 8} (sub-diagonal)
```

### Vandermonde Matrix

```cpp
vector v = {1, 2, 3, 4};

// Generate Vandermonde matrix
matrix V = matrix::Vander(v, 4);
// Columns: [1, x, x^2, x^3]

// Increasing order
matrix V_inc = matrix::Vander(v, 4, true);
```

## Performance Considerations

1. **Matrix Multiplication**: Use MatMul() for matrix products, not * operator
2. **Element-wise Operations**: Math functions applied to matrices are vectorized
3. **Memory Allocation**: Matrix operations create new matrices (use Clone() to avoid)
4. **Type Conversion**: Automatic casting between float and double
5. **Condition Number**: Check Cond() before solving linear systems

## Best Practices

### Choose the Right Operation

```cpp
// Element-wise multiplication
matrix C = A * B;  // Element-wise

// Matrix multiplication
matrix D = A.MatMul(B);  // Linear algebra product

// Inverse vs Pseudo-inverse
matrix inv = A.Inv();      // Square, non-singular
matrix pinv = A.PInv();    // Any matrix
```

### Check Matrix Properties

```cpp
matrix A(100, 100);
A.Random(-10, 10);

// Check condition number
double cond = A.Cond(NORM_L1);
if(cond > 1e10)
    Print("Warning: Matrix is ill-conditioned");

// Check rank
int rank = A.Rank();
Print("Matrix rank: ", rank);

// Check determinant
double det = A.Det();
if(MathAbs(det) < 1e-10)
    Print("Matrix is singular or near-singular");
```

### Numerical Stability

```cpp
// Use SVD for ill-conditioned systems
matrix U, V;
vector singular_values;
if(A.SVD(U, V, singular_values))
{
    // Check smallest singular value
    double min_sv = singular_values.Min();
    if(min_sv < 1e-10)
        Print("Warning: Matrix is nearly singular");
}

// Use LstSq for overdetermined systems
matrix A(10, 3);  // More equations than unknowns
vector b(10);
vector x = A.LstSq(b);  // Least-squares solution
```

## See Also

- [Mathematics Functions](mathematics.md)
- [Matrix and Vector Methods](matrix_and_vector_methods.md)
- [MQL5 Documentation](https://www.mql5.com/en/docs/matrix/matrix_operations)
