# Matrix and Vector Methods

MQL5 provides special data types for matrices and vectors that enable linear algebra operations. These types support a wide range of mathematical operations, from basic manipulations to advanced machine learning functions.

## Overview

Matrix and vector types in MQL5 are designed for efficient numerical computations and linear algebra operations. They support:
- Element-wise mathematical operations
- Matrix algebra (multiplication, decomposition, inversion)
- Statistical calculations
- Machine learning operations
- Dynamic memory allocation

## Data Types

### Matrix Types
```cpp
matrix        // matrix with double elements
matrixf       // matrix with float elements
matrixc       // matrix with complex elements
matrix<double>   // template notation for double matrix
matrix<float>    // template notation for float matrix
```

### Vector Types
```cpp
vector        // vector with double elements
vectorf       // vector with float elements
vectorc       // vector with complex elements
vector<double>   // template notation for double vector
vector<float>    // template notation for float vector
```

## Declaration and Initialization

### Basic Declaration
```cpp
// Without size (no memory allocation)
matrix matrix_a;
matrixf matrix_a2;
vector vector_a;
vectorf vector_a2;

// With specified size (memory allocated)
matrix matrix_b(128, 128);
vector vector_b(256);

// With initialization
matrix matrix_c = {{0.1, 0.2, 0.3}, {0.4, 0.5, 0.6}};
vector vector_c = {1, 2, 3, 4, 5};
```

### Static Initialization Methods
```cpp
// Create matrices with specific patterns
matrix m_eye = matrix::Eye(4, 5);        // Identity matrix
matrix m_full = matrix::Full(3, 4, M_PI); // Fill with value
matrix m_ones = matrix::Ones(5, 5);       // All ones
matrix m_zero = matrix::Zeros(5, 5);      // All zeros
matrix m_tri = matrix::Tri(4, 5, -1);     // Triangular matrix

// Create vectors
vector v_ones = vector::Ones(256);
vector v_zero = vector::Zeros(16);
vector v_full = vector::Full(128, 5.0);
```

## Initialization Methods

### Matrix Creation Functions

#### Eye
Returns a matrix with ones on the diagonal and zeros elsewhere.

```cpp
void matrix.Eye(const int rows, const int cols, const int ndiag = 0)
```

**Parameters:**
- `rows` - Number of rows
- `cols` - Number of columns
- `ndiag` - Diagonal index (0 = main diagonal, default)

#### Identity
Creates a square identity matrix.

```cpp
void matrix.Identity(const int rows)
```

**Parameters:**
- `rows` - Size of square matrix

#### Ones
Creates a matrix filled with ones.

```cpp
void matrix.Ones(const int rows, const int cols)
```

#### Zeros
Creates a matrix filled with zeros.

```cpp
void matrix.Zeros(const int rows, const int cols)
```

#### Full
Creates a matrix filled with a specific value.

```cpp
void matrix.Full(const int rows, const int cols, const scalar value)
```

#### Tri
Constructs a triangular matrix with ones at and below the diagonal.

```cpp
void matrix.Tri(const int rows, const int cols, const int ndiag = 0)
```

#### Init
Initializes a matrix with a custom function.

```cpp
void matrix.Init(const ulong rows, const ulong cols, func)
```

#### Fill
Fills an existing matrix with a value.

```cpp
void matrix.Fill(const scalar value)
```

### Data Import Methods

#### Assign
Copies a matrix, vector, or array with automatic type casting.

```cpp
void matrix.Assign(const matrix a)
void vector.Assign(const vector a)
```

#### CopyIndicatorBuffer
Gets indicator buffer data into a vector.

```cpp
int vector.CopyIndicatorBuffer(const int indicator_handle,
                               const int buffer_num,
                               const int start_pos,
                               const int count)
```

**Return Value:**
- Number of copied elements, or -1 on error

#### CopyRates
Gets historical price data into a matrix or vector.

```cpp
int matrix.CopyRates(const string symbol_name,
                     const ENUM_TIMEFRAMES timeframe,
                     const ulong start_pos,
                     const ulong count)

int vector.CopyRates(const string symbol_name,
                     const ENUM_TIMEFRAMES timeframe,
                     const ulong start_pos,
                     const ulong count,
                     const ENUM_COPY_RATES rate_type)
```

**Parameters:**
- `symbol_name` - Symbol name
- `timeframe` - Timeframe
- `start_pos` - Starting position
- `count` - Number of elements to copy
- `rate_type` - Price type (CLOSE, OPEN, HIGH, LOW, etc.)

#### CopyTicks
Gets tick data into a matrix or vector.

```cpp
int vector.CopyTicks(const string symbol_name,
                     const ulong start_pos,
                     const ulong count,
                     const ENUM_COPY_TICKS flags)

int matrix.CopyTicks(const string symbol_name,
                     const ulong start_pos,
                     const ulong count,
                     const ENUM_COPY_TICKS flags)
```

#### CopyTicksRange
Gets tick data within a date range.

```cpp
int matrix.CopyTicksRange(const string symbol_name,
                          const datetime from_date,
                          const datetime to_date,
                          const ENUM_COPY_TICKS flags)
```

## Manipulation Methods

### Transpose Operations

#### Transpose
Reverses or permutes matrix axes.

```cpp
matrix matrix.Transpose()
```

#### TransposeConjugate
Transposes a complex matrix with conjugation.

```cpp
matrixc matrixc.TransposeConjugate()
```

### Extraction Operations

#### Diag
Extracts a diagonal or constructs a diagonal matrix.

```cpp
void matrix.Diag(const vector v, const int ndiag = 0)
vector matrix.Diag(const int ndiag = 0)
```

#### Row
Returns or sets a row vector.

```cpp
vector matrix.Row(const unsigned long nrow)
bool matrix.Row(const vector v, const unsigned long nrow)
```

#### Col
Returns or sets a column vector.

```cpp
vector matrix.Col(const unsigned long ncol)
bool matrix.Col(const vector v, const unsigned long ncol)
```

### Triangular Operations

#### TriL
Returns lower triangular matrix.

```cpp
matrix matrix.TriL(const int ndiag = 0)
```

#### TriU
Returns upper triangular matrix.

```cpp
matrix matrix.TriU(const int ndiag = 0)
```

### Reshaping Operations

#### Reshape
Changes matrix shape without changing data.

```cpp
void matrix.Reshape(const ulong rows, const ulong cols)
```

#### Resize
Returns a new matrix with changed size.

```cpp
void matrix.Resize(const ulong rows, const ulong cols)
```

### Sorting and Clipping

#### Clip
Limits elements to a specified range.

```cpp
void vector.Clip(const double min_value, const double max_value)
void matrix.Clip(const double min_value, const double max_value)
```

#### Sort
Sorts in place.

```cpp
void vector.Sort(const int mode = 0)
void matrix.Sort(const int axis, const int mode = 0)
```

#### ArgSort
Indirectly sort returning indices.

```cpp
vector vector.ArgSort(const int mode = 0)
matrix matrix.ArgSort(const int axis, const int mode = 0)
```

### Comparison Methods

#### Compare
Compares elements with specified precision.

```cpp
int matrix.Compare(const matrix matrix_c, const double epsilon)
int vector.Compare(const vector vector_c, const double epsilon)
```

**Return Value:**
- Number of mismatched elements

#### CompareByDigits
Compares up to significant digits.

```cpp
int matrix.CompareByDigits(const matrix matrix_c, const int digits)
int vector.CompareByDigits(const vector vector_c, const int digits)
```

#### CompareEqual
Performs absolute comparison.

```cpp
bool matrix.CompareEqual(const matrix matrix_c)
```

### Other Manipulations

#### Copy
Returns a copy of the matrix/vector.

```cpp
matrix matrix.Copy()
vector vector.Copy()
```

#### Flat
Addresses matrix element through one index.

```cpp
double matrix.Flat(const ulong index)
bool matrix.Flat(const ulong index, const double value)
```

#### HasNan
Returns the number of NaN values.

```cpp
ulong matrix.HasNan()
ulong vector.HasNan()
```

#### SwapRows / SwapCols
Swaps rows or columns.

```cpp
bool matrix.SwapRows(const ulong row1, const ulong row2)
bool matrix.SwapCols(const ulong col1, const ulong col2)
```

#### Split
Splits matrix into submatrices.

```cpp
matrix[] matrix.Split(const ulong count, const int axis)
matrix[] matrix.Hsplit(const ulong count)  // Horizontal split
matrix[] matrix.Vsplit(const ulong count)  // Vertical split
```

## Statistical Methods

### Basic Statistics

#### Sum
Returns sum of elements.

```cpp
double vector.Sum()
double matrix.Sum()
vector matrix.Sum(const int axis)
```

#### Mean
Returns arithmetic mean.

```cpp
double vector.Mean()
double matrix.Mean()
vector matrix.Mean(const int axis)
```

#### Median
Returns median value.

```cpp
double vector.Median()
double matrix.Median()
vector matrix.Median(const int axis)
```

#### Std
Returns standard deviation.

```cpp
double vector.Std()
double matrix.Std()
vector matrix.Std(const int axis)
```

#### Var
Returns variance.

```cpp
double vector.Var()
double matrix.Var()
vector matrix.Var(const int axis)
```

### Extremes

#### Max / Min
Returns maximum/minimum value.

```cpp
double vector.Max()
double matrix.Max()
vector matrix.Max(const int axis)

double vector.Min()
double matrix.Min()
vector matrix.Min(const int axis)
```

#### ArgMax / ArgMin
Returns index of max/min value.

```cpp
ulong vector.ArgMax()
double matrix.ArgMax()
vector matrix.ArgMax(const int axis)

ulong vector.ArgMin()
double matrix.ArgMin()
vector matrix.ArgMin(const int axis)
```

#### Ptp
Returns peak-to-peak range (Max - Min).

```cpp
double vector.Ptp()
double matrix.Ptp()
vector matrix.Ptp(const int axis)
```

### Quantiles

#### Percentile
Returns specified percentile.

```cpp
double vector.Percentile(const int percent)
double matrix.Percentile(const int percent)
vector matrix.Percentile(const int percent, const int axis)
```

**Parameters:**
- `percent` - Percentile in range [0, 100]

#### Quantile
Returns specified quantile.

```cpp
double vector.Quantile(const double percent)
double matrix.Quantile(const double percent)
vector matrix.Quantile(const double percent, const int axis)
```

**Parameters:**
- `percent` - Quantile in range [0, 1]

### Correlation and Covariance

#### CorrCoef
Computes Pearson correlation coefficient.

```cpp
double vector.CorrCoef(const vector& v)
matrix matrix.CorrCoef()
```

**Return Value:**
- Correlation in range [-1, 1]

#### Cov
Computes covariance matrix.

```cpp
matrix matrix.Cov()
matrix vector.Cov(const vector& v)
```

#### Correlate
Computes cross-correlation of two vectors.

```cpp
vector vector.Correlate(const vector& v, const ENUM_CORRELATE_MODE mode)
```

#### Convolve
Computes discrete convolution.

```cpp
vector vector.Convolve(const vector& v, const ENUM_CONVOLVE_MODE mode)
```

### Cumulative Operations

#### CumSum
Returns cumulative sum.

```cpp
vector vector.CumSum()
vector matrix.CumSum()
matrix matrix.CumSum(const int axis)
```

#### CumProd
Returns cumulative product.

```cpp
vector vector.CumProd()
vector matrix.CumProd()
matrix matrix.CumProd(const int axis)
```

#### Prod
Returns product of elements.

```cpp
double vector.Prod(const double initial = 1)
double matrix.Prod(const double initial = 1)
vector matrix.Prod(const int axis, const double initial = 1)
```

## Matrix Algebra Operations

### Basic Operations

#### Dot
Dot product of two matrices.

```cpp
matrix matrix.Dot(const matrix b)
```

#### Inner
Inner product of two matrices.

```cpp
matrix matrix.Inner(const matrix b)
```

#### Outer
Outer product of two matrices.

```cpp
matrix matrix.Outer(const matrix b)
```

#### MatMul
Matrix product of two matrices.

```cpp
matrix matrix.MatMul(const matrix b)
vector matrix.MatMul(const vector b)
```

#### MatrixPower
Raises square matrix to integer power.

```cpp
matrix matrix.MatrixPower(const int power)
```

#### Kron
Kronecker product of two matrices.

```cpp
matrix matrix.Kron(const matrix b)
```

### Matrix Decomposition

#### Cholesky
Cholesky decomposition.

```cpp
bool matrix.Cholesky(matrix& L)
```

**Return Value:**
- true if successful, false if matrix is not positive definite

**Parameters:**
- `L` - Output lower triangular matrix

#### QR
QR factorization.

```cpp
bool matrix.QR(matrix& Q, matrix& R)
```

**Parameters:**
- `Q` - Output orthogonal matrix
- `R` - Output upper triangular matrix

#### SVD
Singular value decomposition.

```cpp
bool matrix.SVD(matrix& U, matrix& V, vector& singular_values)
```

**Parameters:**
- `U` - Output left singular vectors
- `V` - Output right singular vectors
- `singular_values` - Output singular values

#### LU
LU decomposition.

```cpp
bool matrix.LU(matrix& L, matrix& U)
```

**Parameters:**
- `L` - Output lower triangular matrix
- `U` - Output upper triangular matrix

#### LUP
LUP decomposition with partial pivoting.

```cpp
bool matrix.LUP(matrix& L, matrix& U, matrix& P)
```

**Parameters:**
- `L` - Output lower triangular matrix
- `U` - Output upper triangular matrix
- `P` - Output permutation matrix

### Eigenvalue Methods

#### Eig
Computes eigenvalues and eigenvectors.

```cpp
bool matrix.Eig(matrix& eigen_vectors, vector& eigen_values)
```

#### EigH
Computes eigenvalues for Hermitian matrix.

```cpp
bool matrix.EigH(matrix& eigen_vectors, vector& eigen_values)
```

#### EigVals
Computes eigenvalues only.

```cpp
bool matrix.EigVals(vector& eigen_values)
```

#### EigValsH
Computes eigenvalues for Hermitian matrix only.

```cpp
bool matrix.EigValsH(vector& eigen_values)
```

### Linear Solvers

#### Solve
Solves linear system Ax = b.

```cpp
vector matrix.Solve(const vector b)
```

#### LstSq
Least-squares solution for non-square/degenerate matrices.

```cpp
vector matrix.LstSq(const vector b)
```

### Matrix Inversion

#### Inv
Computes matrix inverse.

```cpp
matrix matrix.Inv()
```

**Notes:**
- Returns singular matrix if determinant is near zero

#### PInv
Computes Moore-Penrose pseudo-inverse.

```cpp
matrix matrix.PInv()
```

## Feature Methods

### Dimension Methods

#### Rows / Cols
Returns matrix dimensions.

```cpp
ulong matrix.Rows()
ulong matrix.Cols()
```

#### Size
Returns vector size.

```cpp
ulong vector.Size()
```

### Norm Methods

#### Norm
Returns matrix or vector norm.

```cpp
double matrix.Norm(const ENUM_MATRIX_NORM norm)
double vector.Norm(const ENUM_VECTOR_NORM norm)
```

**Norm Types:**
- `NORM_INF` - Infinity norm (maximum absolute row sum)
- `NORM_MINUS_INF` - Negative infinity norm
- `NORM_FROBENIUS` - Frobenius norm
- `NORM_L1` - L1 norm
- `NORM_L2` - L2 norm (Euclidean norm)

#### Cond
Computes condition number.

```cpp
double matrix.Cond(const ENUM_MATRIX_NORM norm)
```

### Determinant Methods

#### Det
Computes determinant.

```cpp
double matrix.Det()
```

#### SLogDet
Computes sign and log of determinant.

```cpp
double matrix.SLogDet(int& sign)
```

**Parameters:**
- `sign` - Output sign of determinant

**Return Value:**
- Natural logarithm of absolute determinant

### Rank Methods

#### Rank
Returns matrix rank using Gaussian method.

```cpp
int matrix.Rank()
```

### Trace Methods

#### Trace
Returns sum of diagonal elements.

```cpp
double matrix.Trace()
```

### Spectrum

#### Spectrum
Computes eigenvalues from AT*A.

```cpp
vector matrix.Spectrum()
```

## Machine Learning Methods

### Activation Functions

MQL5 provides various neural network activation functions and their derivatives:

#### Activation
Applies activation function element-wise.

```cpp
bool matrix.Activation(matrix& result, const ENUM_ACTIVATION_FUNCTION func)
bool vector.Activation(vector& result, const ENUM_ACTIVATION_FUNCTION func)
```

**Activation Functions:**
- `AF_LINEAR` - Linear activation
- `AF_RELU` - Rectified Linear Unit
- `AF_SIGMOID` - Sigmoid function
- `AF_TANH` - Hyperbolic tangent
- `AF_SOFTMAX` - Softmax
- `AF_SWISH` - Swish activation
- `AF_ELU` - Exponential Linear Unit
- `AF_LEAKY_RELU` - Leaky ReLU
- And more...

#### Derivative
Computes activation function derivative.

```cpp
bool matrix.Derivative(matrix& result, const ENUM_ACTIVATION_FUNCTION func)
bool vector.Derivative(vector& result, const ENUM_ACTIVATION_FUNCTION func)
```

### Loss Functions

#### Loss
Computes loss between predicted and target values.

```cpp
double matrix.Loss(const matrix target, const ENUM_LOSS_FUNCTION loss)
```

**Loss Functions:**
- `LOSS_MSE` - Mean Squared Error
- `LOSS_MAE` - Mean Absolute Error
- `LOSS_BCE` - Binary Cross-Entropy
- `LOSS_CCE` - Categorical Cross-Entropy
- And more...

## Special Operations

### Vandermonde Matrix

#### Vander
Generates Vandermonde matrix.

```cpp
matrix matrix.Vander(const vector v, const int cols = -1, const bool increasing = false)
```

### Arange

#### Arange
Generates evenly spaced values.

```cpp
void vector.Arange(const scalar start, const scalar stop, const scalar step = 1)
```

## Performance Considerations

1. **Memory Allocation**: Matrix/vector memory is dynamically allocated
2. **Element-wise Operations**: Math functions apply element-wise automatically
3. **Internal Optimization**: Operations are internally vectorized
4. **Type Casting**: Automatic casting between float and double types
5. **DLL Support**: Matrices and vectors can be passed to DLL functions

## Examples

### Standard Deviation Calculation
```cpp
vector r(10, ArrayRandom);
double avr = r.Mean();
vector d = r - avr;
vector s2 = MathPow(d, 2);
double sum = s2.Sum();
double std = MathSqrt(sum / r.Size());
Print("std(r)=", std);
Print("r.Std()=", r.Std());
```

### Matrix Multiplication
```cpp
matrix a = {{1, 2}, {3, 4}};
matrix b = {{5, 6}, {7, 8}};
matrix c = a.MatMul(b);
Print("c=\n", c);
```

### Linear System Solving
```cpp
// Solve Ax = b
matrix A = {{4, 2}, {3, 1}};
vector b = {10, 7};
vector x = A.Solve(b);
Print("Solution x=", x);
```

### Matrix Decomposition
```cpp
matrix m(3, 3);
m.Random(-10, 10);

// Cholesky decomposition
matrix L;
if(m.Cholesky(L))
    Print("Cholesky L=\n", L);

// QR decomposition
matrix Q, R;
if(m.QR(Q, R))
{
    Print("Q=\n", Q);
    Print("R=\n", R);
}
```

## See Also

- [Mathematics Functions](mathematics.md)
- [Matrix Vector Methods](matrix_vector_methods.md)
- [Operations](operations.md)
- [MQL5 Matrix Documentation](https://www.mql5.com/en/docs/matrix)
