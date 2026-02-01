# Working with Databases

**URL**: https://www.mql5.com/en/docs/database
**Last Updated**: 2026-02-01

## Overview

The functions for working with databases apply the popular and easy-to-use SQLite engine. The convenient feature of this engine is that the entire database is located in a single file on a user PC's hard disk.

## Documentation Content

### SQLite Database Functions

The functions allow for convenient creation of tables, adding data to them, performing modifications and sampling using simple SQL requests:

- Receiving trading history and quotes from any formats
- Saving optimization and test results
- Preparing and exchanging data with other analysis packages
- Storing MQL5 application settings and status

Queries allow using statistical and mathematical functions.

### Performance Considerations

The functions for working with databases allow you to replace the most repetitive large data array handling operations with SQL requests, so that it is often possible to use the DatabaseExecute/DatabasePrepare calls instead of programming complex loops and comparisons. Use the DatabaseReadBind function to conveniently obtain query results in a ready-made structure. The function allows reading all record fields at once within a single call.

To accelerate reading, writing and modification, a database can be opened/created in RAM with the DATABASE_OPEN_MEMORY flag, although such a database is available only to a specific application and is not shared. When working with databases located on the hard disk, bulk data inserts/changes should be wrapped in transactions using DatabaseTransactionBegin/DatabaseTransactionCommit/DatabaseTransactionRollback. This accelerates the process hundreds of times.

### Statistical Functions

- `mode` – mode
- `median` – median (50th percentile)
- `percentile_25` – 25th percentile
- `percentile_75`
- `percentile_90`
- `percentile_95`
- `percentile_99`
- `stddev` or `stddev_samp` — sample standard deviation
- `stddev_pop` — population standard deviation
- `variance` or `var_samp` — sample variance
- `var_pop` — population variance

### Mathematical Functions

- `acos(X)` – arccosine in radians
- `acosh(X)` – hyperbolic arccosine
- `asin(X)` – arcsine in radians
- `asinh(X)` – hyperbolic arcsine
- `atan(X)` – arctangent in radians
- `atan2(X,Y)` – arctangent in radians of the X/Y ratio
- `atanh(X)` – hyperbolic arctangent
- `ceil(X)` – rounding up to an integer
- `ceiling(X)` – rounding up to an integer
- `cos(X)` – angle cosine in radians
- `cosh(X)` – hyperbolic cosine
- `degrees(X)` – convert radians into the angle
- `exp(X)` – exponent
- `floor(X)` – rounding down to an integer
- `ln(X)` – natural logarithm
- `log(B,X)` – logarithm to the indicated base
- `log(X)` – decimal logarithm
- `log10(X)` – decimal logarithm
- `log2(X)` – logarithm to base 2
- `mod(X,Y)` – remainder of division
- `pi()` – approximate Pi
- `pow(X,Y)` – power by the indicated base
- `power(X,Y)` – power by the indicated base
- `radians(X)` – convert the angle into radians
- `sin(X)` – angle sine in radians
- `sinh(X)` – hyperbolic sine
- `sqrt(X)` – square root
- `tan(X)` – angle tangent in radians
- `tanh(X)` – hyperbolic tangent
- `trunc(X)` – truncate to an integer closest to 0

### Example Query

```sql
select
  count(*) as book_count,
  cast(avg(parent) as integer) as mean,
  cast(median(parent) as integer) as median,
  mode(parent) as mode,
  percentile_90(parent) as p90,
  percentile_95(parent) as p95,
  percentile_99(parent) as p99
from moz_bookmarks;
```

## See Also

- [Online Documentation](https://www.mql5.com/en/docs/database)
- [File Functions](files.md)
- [Common Functions](common.md)
