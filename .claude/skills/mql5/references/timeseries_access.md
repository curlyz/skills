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

## Data Caching Considerations

### Terminal Data Caching

The terminal caches timeseries data. Understanding cache behavior is crucial:

```mql5
// Force data synchronization
void EnsureDataSynchronized(string symbol, ENUM_TIMEFRAMES timeframe) {
    bool synced = SeriesInfoInteger(symbol, timeframe, SERIES_SYNCHRONIZED);

    if(!synced) {
        Print("Data not synchronized, waiting...");
        int attempts = 0;
        while(!synced && attempts < 10) {
            Sleep(100);
            synced = SeriesInfoInteger(symbol, timeframe, SERIES_SYNCHRONIZED);
            attempts++;
        }
    }
}
```

### Cached vs Real-Time Data

```mql5
// Check last bar time to verify data freshness
void CheckDataFreshness() {
    datetime lastBarTime = (datetime)SeriesInfoInteger(Symbol(), Period(), SERIES_LASTBAR_DATE);
    datetime currentTime = TimeCurrent();

    long timeDiff = currentTime - lastBarTime;

    if(timeDiff > PeriodSeconds(Period()) * 2) {
        Print("Warning: Data may be stale. Last bar: ", TimeToString(lastBarTime));
    }
}
```

## Multi-Timeframe Examples

### Access Multiple Timeframes

```mql5
void AnalyzeMultipleTimeframes() {
    // Current timeframe data
    double h1Close = iClose(Symbol(), PERIOD_H1, 0);

    // Daily data
    double d1Close = iClose(Symbol(), PERIOD_D1, 0);

    // Weekly data
    double w1High = iHigh(Symbol(), PERIOD_W1, 0);

    // Trend confirmation across timeframes
    bool uptrendH1 = h1Close > iMA(Symbol(), PERIOD_H1, 20, 0, MODE_SMA, PRICE_CLOSE, 0);
    bool uptrendD1 = d1Close > iMA(Symbol(), PERIOD_D1, 50, 0, MODE_SMA, PRICE_CLOSE, 0);

    if(uptrendH1 && uptrendD1) {
        Print("Strong uptrend confirmed on H1 and D1");
    }
}
```

### Multi-Timeframe Trend Analysis

```mql5
enum TrendDirection {
    TREND_UP,
    TREND_DOWN,
    TREND_SIDEWAYS
};

TrendDirection GetTrend(ENUM_TIMEFRAMES tf) {
    double fastMA = iMA(Symbol(), tf, 10, 0, MODE_SMA, PRICE_CLOSE, 0);
    double slowMA = iMA(Symbol(), tf, 20, 0, MODE_SMA, PRICE_CLOSE, 0);

    if(fastMA > slowMA) return TREND_UP;
    if(fastMA < slowMA) return TREND_DOWN;
    return TREND_SIDEWAYS;
}

void MultiTrendAnalysis() {
    TrendDirection h1Trend = GetTrend(PERIOD_H1);
    TrendDirection h4Trend = GetTrend(PERIOD_H4);
    TrendDirection d1Trend = GetTrend(PERIOD_D1);

    if(h1Trend == TREND_UP && h4Trend == TREND_UP && d1Trend == TREND_UP) {
        Print("Strong uptrend across all timeframes");
    }
}
```

## Performance Optimization Tips

### 1. Use Static Arrays for Frequent Access

```mql5
// In OnTick() or OnCalculate(), use static arrays
void OnTick() {
    static MqlRates rates[100];  // Allocated once
    static bool initialized = false;

    if(!initialized) {
        ArraySetAsSeries(rates, true);
        initialized = true;
    }

    // Copy without reallocation overhead
    CopyRates(Symbol(), Period(), 0, 100, rates);

    // Use rates...
}
```

### 2. Batch Data Requests

```mql5
// GOOD - Single request for all OHLCV
MqlRates rates[];
CopyRates(Symbol(), Period(), 0, 100, rates);

// BAD - Multiple requests
double opens[], highs[], lows[], closes[];
CopyOpen(Symbol(), Period(), 0, 100, opens);
CopyHigh(Symbol(), Period(), 0, 100, highs);
CopyLow(Symbol(), Period(), 0, 100, lows);
CopyClose(Symbol(), Period(), 0, 100, closes);
```

### 3. Check Data Availability First

```mql5
void SafeDataAccess() {
    int requiredBars = 100;

    // Check availability first
    int availableBars = Bars(Symbol(), Period());
    if(availableBars < requiredBars) {
        Print("Not enough bars: ", availableBars, " < ", requiredBars);
        return;
    }

    // Now safe to copy
    MqlRates rates[];
    CopyRates(Symbol(), Period(), 0, requiredBars, rates);
}
```

## Error Handling for Missing Data

### Robust Data Copying

```mql5
bool SafeCopyRates(string symbol, ENUM_TIMEFRAMES timeframe, int count, MqlRates &rates[]) {
    ResetLastError();

    // Check data availability
    int available = Bars(symbol, timeframe);
    if(available < count) {
        Print("Not enough bars. Required: ", count, " Available: ", available);
        count = available;  // Adjust to available
    }

    // Check synchronization
    bool synced = (bool)SeriesInfoInteger(symbol, timeframe, SERIES_SYNCHRONIZED);
    if(!synced) {
        Print("Warning: Data may not be synchronized");
    }

    // Attempt copy
    int copied = CopyRates(symbol, timeframe, 0, count, rates);

    if(copied <= 0) {
        int error = GetLastError();
        Print("Failed to copy rates. Error: ", error);
        return false;
    }

    if(copied < count) {
        Print("Warning: Copied ", copied, " bars instead of ", count);
    }

    return true;
}
```

### Handle Partial Data

```mql5
void ProcessDataWithErrorHandling() {
    MqlRates rates[];
    ArraySetAsSeries(rates, true);

    int requested = 100;
    int copied = CopyRates(Symbol(), Period(), 0, requested, rates);

    if(copied <= 0) {
        Print("Error: ", GetLastError());
        return;
    }

    if(copied < requested) {
        Print("Warning: Only ", copied, " bars available");
    }

    // Process available data
    for(int i = 0; i < copied; i++) {
        // Safe access to rates[i]
    }
}
```

## Cross-References to Indicator Functions

### Using Timeseries with Indicators

```mql5
// Combine price data with indicator values
void PriceWithIndicator() {
    // Get price data
    MqlRates rates[];
    CopyRates(Symbol(), Period(), 0, 100, rates);

    // Get indicator data
    int maHandle = iMA(Symbol(), Period(), 20, 0, MODE_SMA, PRICE_CLOSE);
    double maBuffer[];
    CopyBuffer(maHandle, 0, 0, 100, maBuffer);

    // Analyze relationship
    for(int i = 0; i < 100; i++) {
        if(rates[i].close > maBuffer[i]) {
            // Price above MA
        }
    }

    IndicatorRelease(maHandle);
}
```

### Indicator Buffer Access Patterns

```mql5
// Multi-buffer indicator (MACD, etc.)
void MultiBufferIndicator() {
    int macdHandle = iMACD(Symbol(), Period(), 12, 26, 9, PRICE_CLOSE);

    double mainBuffer[];
    double signalBuffer[];

    ArraySetAsSeries(mainBuffer, true);
    ArraySetAsSeries(signalBuffer, true);

    // Copy main buffer (index 0)
    CopyBuffer(macdHandle, 0, 0, 100, mainBuffer);

    // Copy signal buffer (index 1)
    CopyBuffer(macdHandle, 1, 0, 100, signalBuffer);

    // Detect crossover
    if(mainBuffer[1] < signalBuffer[1] && mainBuffer[0] > signalBuffer[0]) {
        Print("Bullish MACD crossover");
    }

    IndicatorRelease(macdHandle);
}
```

## See Also

- [Timeseries Functions (Comprehensive)](timeseries_functions.md) - Complete function reference with examples
- [Market Information](market_info.md) - Current market data
- [Account Information](account_info.md) - Account status
- [Technical Indicators](technical_indicators.md) - Built-in indicator functions
- [Array Functions](https://www.mql5.com/en/docs/array/arrayfunctions) - ArraySetAsSeries and array operations

**Official Documentation:** [MQL5 Timeseries and Indicators Access](https://www.mql5.com/en/docs/series)
