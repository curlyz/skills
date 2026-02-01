# Date and Time

This section contains functions for working with date and time.

## Table of Contents

- [TimeCurrent](#timecurrent)
- [TimeTradeServer](#timetradeserver)
- [TimeLocal](#timelocal)
- [TimeGMT](#timegmt)
- [TimeToString](#timetostring)
- [StringToTime](#stringtotime)
- [See Also](#see-also)

## TimeCurrent

Returns the last known server time (time of the last quote).

```mql5
datetime TimeCurrent();
```

**Return Value:**
Value of datetime type containing the last known server time.

## TimeTradeServer

Returns the calculated server time.

```mql5
datetime TimeTradeServer(
   datetime local_time=NULL  // Local time value
   );
```

**Parameters:**
- `local_time`: Local time value. If not specified, the current local time is used.

**Return Value:**
Value of datetime type containing the calculated server time.

## TimeLocal

Returns local computer time.

```mql5
datetime TimeLocal();
```

**Return Value:**
Value of datetime type containing the local computer time.

## TimeGMT

Returns GMT time.

```mql5
datetime TimeGMT();
```

**Return Value:**
Value of datetime type containing GMT time.

## TimeToString

Converts a value of datetime type (number of seconds since 01.01.1970) into a string.

```mql5
string TimeToString(
   datetime value,      // Value to be converted
   int mode=TIME_DATE|TIME_MINUTES  // Output format
   );
```

**Parameters:**
- `value`: Time value to be converted
- `mode`: Optional output format flag. Can be one of:
  - TIME_DATE - output as "yyyy.mm.dd"
  - TIME_MINUTES - output as "hh:mi"
  - TIME_SECONDS - output as "hh:mi:ss"
  - Combination of flags (e.g., TIME_DATE|TIME_MINUTES)

**Return Value:**
String with the formatted time/date.

## StringToTime

Converts a string in "yyyy.mm.dd hh:mi" format into datetime type.

```mql5
datetime StringToTime(
   string value  // String value
   );
```

**Return Value:**
Datetime value.

## TimeToStruct

Converts a value of datetime type into a structure of MqlDateTime type.

```mql5
bool TimeToStruct(
   datetime dt,       // Source value
   MqlDateTime& dt_struct  // Reference to the structure
   );
```

**Parameters:**
- `dt`: Source datetime value
- `dt_struct`: Reference to the MqlDateTime structure

**Return Value:**
Returns true if successful, otherwise false.

## StructToTime

Converts a structure of MqlDateTime type into a value of datetime type.

```mql5
datetime StructToTime(
   MqlDateTime& dt_struct  // Structure
   );
```

**Return Value:**
Datetime value.

## MqlDateTime Structure

```mql5
struct MqlDateTime
  {
   int year;        // Year
   int mon;         // Month
   int day;         // Day
   int hour;        // Hour
   int min;         // Minute
   int sec;         // Second
   int day_of_week; // Day of week (0-Sunday, 1-Monday, ..., 6-Saturday)
   int day_of_year; // Day of year (1-365 or 366)
  };
```
