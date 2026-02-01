# Timeseries and Indicators Access

**Source:** https://www.mql5.com/en/docs/series

## Table of Contents

- [Overview](#overview)
- [Important Concepts](#important-concepts)
- [Functions List](#functions-list)
- [Accessing Timeseries Data](#accessing-timeseries-data)
- [Working with Indicators](#working-with-indicators)
- [See Also](#see-also)

## Overview

These are functions for working with timeseries and indicators. A timeseries differs from the usual data array by its reverse ordering - elements of timeseries are indexed from the end of an array to its beginning (from the most recent data to the oldest ones).

## Important Concepts

### Indexing Direction
- **Timeseries arrays**: Indexed from end to beginning (0 = most recent/current bar)
- **Regular arrays**: Indexed from beginning to end (0 = oldest element)

To copy timeseries values and indicator data, use dynamic arrays. Copying functions automatically allocate the necessary size.

### Performance Consideration
If timeseries and indicator values need to be copied often (e.g., at each call of OnTick() or OnCalculate()), use **statically distributed arrays** instead of dynamic arrays to avoid memory allocation overhead during testing and optimization.

### Asynchronous Access
Access to indicator and timeseries data is implemented irrespective of whether the requested data are ready:
- **Custom indicators**: Functions return error immediately if no data
- **Expert Advisors/Scripts**: Multiple attempts are made with small pauses to download data

## Key Functions

### Data Information Functions

| Function | Description |
|----------|-------------|
| `SeriesInfoInteger` | Returns information about the state of historical data |
| `Bars` | Returns the number of bars in history for a specified symbol and period |
| `BarsCalculated` | Returns the number of calculated data in an indicator buffer |
| `IndicatorCreate` | Creates a technical indicator using MqlParam parameters |
| `IndicatorParameters` | Returns parameters of an indicator by handle |
| `IndicatorRelease` | Releases indicator handle and frees calculation block |

### Data Copying Functions

| Function | Description |
|----------|-------------|
| `CopyBuffer` | Gets data from a specified indicator buffer into an array |
| `CopyRates` | Gets history data of Rates structure for a symbol/period |
| `CopySeries` | Gets synchronized timeseries from Rates structure |
| `CopyTime` | Gets bar opening time history |
| `CopyOpen` | Gets bar opening price history |
| `CopyHigh` | Gets maximal bar price history |
| `CopyLow` | Gets minimal bar price history |
| `CopyClose` | Gets bar closing price history |
| `CopyTickVolume` | Gets tick volume history |
| `CopyRealVolume` | Gets trade volume history |
| `CopySpread` | Gets spread history |
| `CopyTicks` | Gets ticks in MqlTick format |
| `CopyTicksRange` | Gets ticks within specified date range |

### Simplified Access Functions (i* functions)

| Function | Description |
|----------|-------------|
| `iBars` | Returns number of bars for symbol/period |
| `iBarShift` | Returns index of bar corresponding to specified time |
| `iClose` | Returns Close price for bar (by shift) |
| `iHigh` | Returns High price for bar (by shift) |
| `iHighest` | Returns index of highest found value |
| `iLow` | Returns Low price for bar (by shift) |
| `iLowest` | Returns index of lowest found value |
| `iOpen` | Returns Open price for bar (by shift) |
| `iTime` | Returns opening time for bar (by shift) |
| `iTickVolume` | Returns tick volume for bar |
| `iRealVolume` | Returns real volume for bar |
| `iVolume` | Returns tick volume for bar |
| `iSpread` | Returns spread value for bar |

## Array Indexing Example

```mql5
// Timeseries array (indexed from current to past)
datetime TimeAsSeries[];
ArraySetAsSeries(TimeAsSeries, true);
int copied = CopyTime(NULL, 0, 0, 10, TimeAsSeries);

// Output:
// TimeAsSeries[0] = 2009.06.11 14:00:00  // Current bar
// TimeAsSeries[1] = 2009.06.11 13:00:00  // Previous bar
// TimeAsSeries[9] = 2009.06.11 05:00:00  // Oldest bar

// Regular array (indexed from past to current)
datetime ArrayNotSeries[];
ArraySetAsSeries(ArrayNotSeries, false);
copied = CopyTime(NULL, 0, 0, 10, ArrayNotSeries);

// Output:
// ArrayNotSeries[0] = 2009.06.11 05:00:00  // Oldest bar
// ArrayNotSeries[9] = 2009.06.11 14:00:00  // Current bar
```

## Common Usage Patterns

### Copy Price Data
```mql5
MqlRates rates[];
ArraySetAsSeries(rates, true);

int copied = CopyRates(Symbol(), Period(), 0, 100, rates);
if(copied <= 0) {
    Print("Failed to copy rates");
    return;
}

// Access recent data
double currentClose = rates[0].close;
double previousClose = rates[1].close;
```

### Copy Indicator Buffer
```mql5
int maHandle = iMA(Symbol(), Period(), 20, 0, MODE_SMA, PRICE_CLOSE);
double maBuffer[];
ArraySetAsSeries(maBuffer, true);

CopyBuffer(maHandle, 0, 0, 100, maBuffer);

// Access recent indicator values
double currentMA = maBuffer[0];
double previousMA = maBuffer[1];
```

### Get Bar by Time
```mql5
datetime targetTime = D'2023.01.01 12:00';
int barShift = iBarShift(Symbol(), Period(), targetTime);

if(barShift >= 0) {
    double high = iHigh(Symbol(), Period(), barShift);
    double low = iLow(Symbol(), Period(), barShift);
}
```

### Find Highest/Lowest Values
```mql5
// Find highest high in last 20 bars
int highestBar = iHighest(Symbol(), Period(), MODE_HIGH, 20, 0);
double highestHigh = iHigh(Symbol(), Period(), highestBar);

// Find lowest low in last 20 bars
int lowestBar = iLowest(Symbol(), Period(), MODE_LOW, 20, 0);
double lowestLow = iLow(Symbol(), Period(), lowestBar);
```

## See Also

- [MQL5 Reference - Timeseries and Indicators Access](https://www.mql5.com/en/docs/series)
- [Array Functions - ArraySetAsSeries](https://www.mql5.com/en/docs/array/arrayfunctions)
- [Technical Indicators](https://www.mql5.com/en/docs/indicators)
