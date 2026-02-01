---
name: timeseries-functions
description: Comprehensive reference for MQL5 timeseries and indicator data access functions. Use when working with historical price data, indicator buffers, tick data, or market information retrieval.
---

# Timeseries and Indicator Access Functions

## Table of Contents

- [Overview](#overview)
- [Timeseries Concepts](#timeseries-concepts)
- [Function Categories](#function-categories)
  - [Historical Data Information](#historical-data-information)
  - [Price Data Copying Functions](#price-data-copying-functions)
  - [Indicator Data Functions](#indicator-data-functions)
  - [Tick Data Functions](#tick-data-functions)
  - [Direct Access Functions](#direct-access-functions)
  - [Utility Functions](#utility-functions)
- [Practical Examples](#practical-examples)
- [Performance Considerations](#performance-considerations)
- [Best Practices](#best-practices)
- [See Also](#see-also)

## Overview

Timeseries functions in MQL5 provide access to historical market data including price quotes (OHLC), volumes, spreads, and indicator values. These are the **core functions** for any trading strategy or indicator development.

### Key Characteristics

- **Asynchronous Access**: Data requests may require time to download/calculate
- **Reverse Indexing**: Timeseries are indexed from present (0) to past
- **Dynamic Arrays**: Copying functions can auto-allocate array sizes
- **Multiple Timeframes**: Access data for any symbol and period combination

### Why Timeseries Matter

Every trading strategy needs to:
1. Read historical OHLCV data
2. Access indicator values (MA, RSI, MACD, etc.)
3. Analyze tick-by-tick price movements
4. Synchronize data across multiple timeframes
5. Check data availability and synchronization status

## Timeseries Concepts

### Indexing Direction

Timeseries use **reverse indexing** - index 0 is the current (most recent) bar:

```
Array (timeseries mode):
Index  0  1  2  3  4  5  ...
Data  [Current] [Bar-1] [Bar-2] [Bar-3] ... [Oldest]

Physical memory:
[Oldest] ... [Bar-3] [Bar-2] [Bar-1] [Current]
```

### ArraySetAsSeries()

```mql5
double closePrices[];
ArraySetAsSeries(closePrices, true);  // Enable timeseries indexing
// Now closePrices[0] = current bar close
// closePrices[1] = previous bar close
```

### Data Synchronization

Historical data must be downloaded/synchronized before access:

```mql5
// Check if data is synchronized
bool synced = SeriesInfoInteger(Symbol(), Period(), SERIES_SYNCHRONIZED);
if(!synced) {
    Print("Data not synchronized yet...");
}
```

## Function Categories

### Historical Data Information

#### SeriesInfoInteger()

Returns information about the state of historical data for a symbol/period.

**Syntax:**
```mql5
long SeriesInfoInteger(
    string                      symbol_name,      // Symbol name
    ENUM_TIMEFRAMES             timeframe,         // Period
    ENUM_SERIES_INFO_INTEGER    prop_id            // Property identifier
);
```

**Properties:**
- `SERIES_BARS_COUNT` - Total number of bars available
- `SERIES_FIRSTDATE` - First date in local history
- `SERIES_SERVER_FIRSTDATE` - First date available on server
- `SERIES_SYNCHRONIZED` - Data synchronization status
- `SERIES_TERMINAL_FIRSTDATE` - First date in terminal
- `SERIES_LASTBAR_DATE` - Last bar time

**Example:**
```mql5
long barCount = SeriesInfoInteger(Symbol(), Period(), SERIES_BARS_COUNT);
bool isSynced = SeriesInfoInteger(Symbol(), Period(), SERIES_SYNCHRONIZED);

Print("Bars available: ", barCount);
Print("Data synchronized: ", isSynced ? "Yes" : "No");
```

---

#### Bars()

Returns the number of bars in history for a specified symbol and period.

**Syntax:**
```mql5
int Bars(
    string           symbol_name,    // Symbol name
    ENUM_TIMEFRAMES  timeframe       // Period
);
```

**Example:**
```mql5
int h1Bars = Bars("EURUSD", PERIOD_H1);
Print("EURUSD H1 bars: ", h1Bars);
```

---

#### BarsCalculated()

Returns the number of calculated values in an indicator buffer.

**Syntax:**
```mql5
int BarsCalculated(
    int  indicator_handle    // Indicator handle
);
```

**Example:**
```mql5
int maHandle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);
int calculated = BarsCalculated(maHandle);
Print("MA values calculated: ", calculated);
```

---

### Price Data Copying Functions

#### CopyRates()

Copies OHLCV data from history into an array of MqlRates structures.

**Syntax (3 variants):**

1. **By position:**
```mql5
int CopyRates(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,      // Start position (0 = current bar)
    int              count,          // Number of bars to copy
    MqlRates         rates_array[]   // Output array
);
```

2. **By start date:**
```mql5
int CopyRates(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    datetime         start_time,     // Start time
    int              count,          // Number of bars to copy
    MqlRates         rates_array[]   // Output array
);
```

3. **By date range:**
```mql5
int CopyRates(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    datetime         start_time,     // Start time
    datetime         stop_time,      // End time
    MqlRates         rates_array[]   // Output array
);
```

**MqlRates Structure:**
```mql5
struct MqlRates {
    datetime time;        // Bar open time
    double   open;        // Open price
    double   high;        // High price
    double   low;         // Low price
    double   close;       // Close price
    long     tick_volume; // Tick volume
    int      spread;      // Spread
    long     real_volume; // Trade volume (if available)
};
```

**Example:**
```mql5
MqlRates rates[];
ArraySetAsSeries(rates, true);

// Copy last 100 bars
int copied = CopyRates(Symbol(), Period(), 0, 100, rates);

if(copied > 0) {
    // Access current bar data
    Print("Current bar open: ", rates[0].open);
    Print("Current bar high: ", rates[0].high);
    Print("Current bar low: ", rates[0].low);
    Print("Current bar close: ", rates[0].close);
    Print("Current bar volume: ", rates[0].tick_volume);
}
```

---

#### CopyTime()

Copies bar opening times into an array.

**Syntax:**
```mql5
int CopyTime(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    datetime         time_array[]
);
```

**Example:**
```mql5
datetime times[];
ArraySetAsSeries(times, true);
int copied = CopyTime(Symbol(), Period(), 0, 100, times);

for(int i = 0; i < copied; i++) {
    Print("Bar ", i, " time: ", TimeToString(times[i]));
}
```

---

#### CopyOpen()

Copies open prices into an array.

**Syntax:**
```mql5
int CopyOpen(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    double           open_array[]
);
```

**Example:**
```mql5
double opens[];
ArraySetAsSeries(opens, true);
CopyOpen(Symbol(), Period(), 0, 100, opens);
```

---

#### CopyHigh()

Copies high prices into an array.

**Syntax:**
```mql5
int CopyHigh(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    double           high_array[]
);
```

---

#### CopyLow()

Copies low prices into an array.

**Syntax:**
```mql5
int CopyLow(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    double           low_array[]
);
```

---

#### CopyClose()

Copies close prices into an array.

**Syntax:**
```mql5
int CopyClose(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    double           close_array[]
);
```

**Example:**
```mql5
double closes[];
ArraySetAsSeries(closes, true);
int copied = CopyClose(Symbol(), Period(), 0, 100, closes);

// Calculate simple moving average
double sum = 0;
int period = 20;
if(copied >= period) {
    for(int i = 0; i < period; i++) {
        sum += closes[i];
    }
    double sma = sum / period;
    Print("SMA(", period, "): ", sma);
}
```

---

#### CopyTickVolume()

Copies tick volumes into an array.

**Syntax:**
```mql5
int CopyTickVolume(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    long             volume_array[]
);
```

---

#### CopyRealVolume()

Copies trade volumes (exchange data) into an array.

**Syntax:**
```mql5
int CopyRealVolume(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    long             volume_array[]
);
```

---

#### CopySpread()

Copies spread values into an array.

**Syntax:**
```mql5
int CopySpread(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              start_pos,
    int              count,
    int              spread_array[]
);
```

---

#### CopySeries()

Gets synchronized timeseries data from MqlRates structure (optimized for multiple fields).

**Syntax:**
```mql5
int CopySeries(
    string           symbol_name,
    ENUM_TIMEFRAMES  timeframe,
    int              count,          // Number of elements
    uint             flags,          // Fields to copy (bitwise combination)
    datetime         time_buffer[],  // Time buffer (optional)
    double           open_buffer[],  // Open buffer (optional)
    double           high_buffer[],  // High buffer (optional)
    double           low_buffer[],   // Low buffer (optional)
    double           close_buffer[], // Close buffer (optional)
    long             tick_volume_buffer[], // Tick volume (optional)
    long             volume_buffer[],       // Real volume (optional)
    int              spread_buffer[]        // Spread (optional)
);
```

**Flags:**
- `COPY_TICKS_TIME` - Copy time
- `COPY_TICKS_OPEN` - Copy open
- `COPY_TICKS_HIGH` - Copy high
- `COPY_TICKS_LOW` - Copy low
- `COPY_TICKS_CLOSE` - Copy close
- `COPY_TICKS_VOLUME` - Copy tick volume
- `COPY_TICKS_REAL_VOLUME` - Copy real volume

**Example:**
```mql5
datetime time[];
double   open[], high[], low[], close[];
long     volume[];

ArraySetAsSeries(time, true);
ArraySetAsSeries(open, true);
ArraySetAsSeries(high, true);
ArraySetAsSeries(low, true);
ArraySetAsSeries(close, true);

uint flags = COPY_TICKS_TIME | COPY_TICKS_OPEN | COPY_TICKS_HIGH |
             COPY_TICKS_LOW | COPY_TICKS_CLOSE | COPY_TICKS_VOLUME;

int copied = CopySeries(Symbol(), Period(), 100, flags,
                        time, open, high, low, close, volume);
```

---

### Indicator Data Functions

#### CopyBuffer()

Copies data from a specified indicator buffer into an array.

**Syntax (3 variants):**

1. **By position:**
```mql5
int CopyBuffer(
    int       indicator_handle,  // Indicator handle
    int       buffer_num,        // Buffer index (0-based)
    int       start_pos,         // Start position
    int       count,             // Number of values
    double    buffer[]           // Output array
);
```

2. **By start date:**
```mql5
int CopyBuffer(
    int       indicator_handle,
    int       buffer_num,
    datetime  start_time,
    int       count,
    double    buffer[]
);
```

3. **By date range:**
```mql5
int CopyBuffer(
    int       indicator_handle,
    int       buffer_num,
    datetime  start_time,
    datetime  stop_time,
    double    buffer[]
);
```

**Example:**
```mql5
// Create Moving Average indicator
int maHandle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);

if(maHandle == INVALID_HANDLE) {
    Print("Failed to create MA indicator");
    return;
}

// Copy MA values
double maBuffer[];
ArraySetAsSeries(maBuffer, true);
int copied = CopyBuffer(maHandle, 0, 0, 100, maBuffer);

if(copied > 0) {
    Print("Current MA value: ", maBuffer[0]);
    Print("Previous MA value: ", maBuffer[1]);
}

// Don't forget to release the indicator
IndicatorRelease(maHandle);
```

---

#### IndicatorRelease()

Removes an indicator handle and releases its calculation block.

**Syntax:**
```mql5
bool IndicatorRelease(
    int  indicator_handle    // Indicator handle
);
```

**Example:**
```mql5
// Always release indicators when done
int maHandle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);

// ... use the indicator ...

IndicatorRelease(maHandle);  // Clean up
```

---

#### IndicatorCreate()

Creates a custom indicator by parameters.

**Syntax:**
```mql5
int IndicatorCreate(
    string              symbol_name,
    ENUM_TIMEFRAMES     timeframe,
    ENUM_INDICATOR      indicator_type,   // Indicator type
    int                 parameters_count, // Number of parameters
    const MqlParam&     parameters_array[], // Parameters array
);
```

---

#### IndicatorParameters()

Returns indicator parameters by handle.

**Syntax:**
```mql5
bool IndicatorParameters(
    int         indicator_handle,
    MqlParam&   parameters_array[]
);
```

---

### Tick Data Functions

#### CopyTicks()

Copies tick data into an array.

**Syntax:**
```mql5
int CopyTicks(
    string        symbol_name,      // Symbol
    MqlTick&      ticks_array[],    // Output array
    uint          flags,            // Tick type flags
    ulong         from,             // From date (milliseconds since 1970)
    uint          count             // Number of ticks
);
```

**Flags:**
- `COPY_TICKS_INFO` - Ticks with Bid and/or Ask changes
- `COPY_TICKS_TRADE` - Ticks with Last and Volume changes
- `COPY_TICKS_ALL` - All ticks

**MqlTick Structure:**
```mql5
struct MqlTick {
    datetime     time;          // Last quote time
    double       bid;           // Bid price
    double       ask;           // Ask price
    double       last;          // Last trade price
    ulong        volume;        // Last trade volume
    long         time_msc;      // Time in milliseconds
    uint         flags;         // Tick flags
    double       volume_real;   // Volume with greater accuracy
};
```

**Tick Flags:**
- `TICK_FLAG_BID` - Bid changed
- `TICK_FLAG_ASK` - Ask changed
- `TICK_FLAG_LAST` - Last changed
- `TICK_FLAG_VOLUME` - Volume changed
- `TICK_FLAG_BUY` - Buy trade
- `TICK_FLAG_SELL` - Sell trade

**Example:**
```mql5
MqlTick ticks[];
// Request last 1000 ticks
int copied = CopyTicks(Symbol(), ticks, COPY_TICKS_ALL, 0, 1000);

Print("Received ", copied, " ticks");

for(int i = 0; i < copied; i++) {
    string type = "";
    if(ticks[i].flags & TICK_FLAG_BUY) type = "BUY";
    else if(ticks[i].flags & TICK_FLAG_SELL) type = "SELL";

    Print(TimeToString(ticks[i].time), " ", type,
          " Bid: ", ticks[i].bid,
          " Ask: ", ticks[i].ask);
}
```

---

#### CopyTicksRange()

Copies ticks within a specified date range.

**Syntax:**
```mql5
int CopyTicksRange(
    string        symbol_name,
    MqlTick&      ticks_array[],
    uint          flags,
    ulong         from_time,       // Start time (milliseconds)
    ulong         to_time          // End time (milliseconds)
);
```

**Example:**
```mql5
MqlTick ticks[];

// Get today's ticks
datetime today = StringToTime(TimeToString(TimeCurrent(), TIME_DATE));
ulong from = (ulong)today * 1000;
ulong to = (ulong)(today + PeriodSeconds(PERIOD_D1)) * 1000;

int copied = CopyTicksRange(Symbol(), ticks, COPY_TICKS_ALL, from, to);
Print("Ticks today: ", copied);
```

---

### Direct Access Functions

These functions provide MQL4-style direct access to price data. They perform synchronous requests and return a single value.

#### iClose()

Returns the close price of a specified bar.

**Syntax:**
```mql5
double iClose(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift       // Bar index (0 = current bar)
);
```

**Example:**
```mql5
double currentClose = iClose(Symbol(), Period(), 0);
double prevClose = iClose(Symbol(), Period(), 1);
```

---

#### iOpen()

Returns the open price of a specified bar.

**Syntax:**
```mql5
double iOpen(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iHigh()

Returns the high price of a specified bar.

**Syntax:**
```mql5
double iHigh(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iLow()

Returns the low price of a specified bar.

**Syntax:**
```mql5
double iLow(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iTime()

Returns the opening time of a specified bar.

**Syntax:**
```mql5
datetime iTime(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iVolume()

Returns the tick volume of a specified bar.

**Syntax:**
```mql5
long iVolume(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iTickVolume()

Returns the tick volume (alias for iVolume()).

**Syntax:**
```mql5
long iTickVolume(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iRealVolume()

Returns the real trade volume (exchange data).

**Syntax:**
```mql5
long iRealVolume(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iSpread()

Returns the spread value of a specified bar.

**Syntax:**
```mql5
int iSpread(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               shift
);
```

---

#### iBars()

Returns the number of bars available in history.

**Syntax:**
```mql5
int iBars(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe
);
```

**Example:**
```mql5
int bars = iBars("EURUSD", PERIOD_H1);
Print("EURUSD H1 has ", bars, " bars");
```

---

#### iBarShift()

Returns the bar index corresponding to a specified time.

**Syntax:**
```mql5
int iBarShift(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    datetime          time,
    bool              exact = false    // Exact match required
);
```

**Example:**
```mql5
datetime targetTime = D'2024.01.15 12:00';
int shift = iBarShift(Symbol(), Period(), targetTime);

if(shift >= 0) {
    Print("Bar index for ", targetTime, " is: ", shift);
    Print("Close price: ", iClose(Symbol(), Period(), shift));
}
```

---

#### iHighest()

Returns the index of the highest value in a series.

**Syntax:**
```mql5
int iHighest(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               type,           // Data type (PRICE_CLOSE, etc.)
    int               count = WHOLE_ARRAY,  // Search count
    int               start = 0       // Start position
);
```

**Data Types:**
- `PRICE_OPEN` - Open prices
- `PRICE_HIGH` - High prices
- `PRICE_LOW` - Low prices
- `PRICE_CLOSE` - Close prices
- `PRICE_MEDIAN` - Median price (high+low)/2
- `PRICE_TYPICAL` - Typical price (high+low+close)/3
- `PRICE_WEIGHTED` - Weighted close (high+low+close+close)/4

**Example:**
```mql5
// Find highest close in last 20 bars
int highestIdx = iHighest(Symbol(), Period(), PRICE_CLOSE, 20, 0);
double highestClose = iClose(Symbol(), Period(), highestIdx);
Print("Highest close (last 20 bars): ", highestClose);
```

---

#### iLowest()

Returns the index of the lowest value in a series.

**Syntax:**
```mql5
int iLowest(
    string            symbol_name,
    ENUM_TIMEFRAMES   timeframe,
    int               type,
    int               count = WHOLE_ARRAY,
    int               start = 0
);
```

**Example:**
```mql5
// Find lowest low in last 50 bars
int lowestIdx = iLowest(Symbol(), Period(), PRICE_LOW, 50, 0);
double lowestLow = iLow(Symbol(), Period(), lowestIdx);
Print("Lowest low (last 50 bars): ", lowestLow);
```

---

### Utility Functions

#### ArraySetAsSeries()

Sets the array indexing direction (timeseries mode).

**Syntax:**
```mql5
bool ArraySetAsSeries(
    void&  array[],
    bool   as_series    // true = reverse indexing (0 = newest)
);
```

#### ArrayGetAsSeries()

Checks if array is in timeseries mode.

**Syntax:**
```mql5
bool ArrayGetAsSeries(
    const void&  array[]
);
```

---

## Practical Examples

### Example 1: Reading Historical Price Data

```mql5
void OnStart() {
    MqlRates rates[];
    ArraySetAsSeries(rates, true);

    // Copy last 100 bars
    int copied = CopyRates(Symbol(), Period(), 0, 100, rates);

    if(copied <= 0) {
        Print("Error copying rates: ", GetLastError());
        return;
    }

    // Analyze data
    double avgRange = 0;
    for(int i = 0; i < copied; i++) {
        double range = rates[i].high - rates[i].low;
        avgRange += range;
    }
    avgRange /= copied;

    Print("Average range (last ", copied, " bars): ", avgRange);
}
```

---

### Example 2: Accessing Multiple Indicator Buffers

```mql5
void OnStart() {
    // Create MACD indicator (has 2 buffers: main and signal)
    int macdHandle = iMACD(Symbol(), Period(), 12, 26, 9, PRICE_CLOSE);

    if(macdHandle == INVALID_HANDLE) {
        Print("Failed to create MACD");
        return;
    }

    double mainBuffer[];
    double signalBuffer[];
    ArraySetAsSeries(mainBuffer, true);
    ArraySetAsSeries(signalBuffer, true);

    // Copy main buffer (index 0)
    int copiedMain = CopyBuffer(macdHandle, 0, 0, 100, mainBuffer);

    // Copy signal buffer (index 1)
    int copiedSignal = CopyBuffer(macdHandle, 1, 0, 100, signalBuffer);

    if(copiedMain > 0 && copiedSignal > 0) {
        // Check for MACD crossover
        bool bullishCrossover = (mainBuffer[1] < signalBuffer[1]) &&
                                (mainBuffer[0] > signalBuffer[0]);

        if(bullishCrossover) {
            Print("Bullish MACD crossover detected!");
        }
    }

    IndicatorRelease(macdHandle);
}
```

---

### Example 3: Multi-Timeframe Analysis

```mql5
void OnTick() {
    // Get current chart data
    double currentClose = iClose(Symbol(), Period(), 0);

    // Get daily close price
    double dailyClose = iClose(Symbol(), PERIOD_D1, 0);

    // Get weekly high (last 5 weeks)
    int highestIdx = iHighest(Symbol(), PERIOD_W1, PRICE_HIGH, 5, 0);
    double weeklyHigh = iHigh(Symbol(), PERIOD_W1, highestIdx);

    // Trading logic
    if(currentClose > dailyClose && currentClose < weeklyHigh) {
        Print("Price above daily close but below weekly high");
        // Implement trading strategy...
    }
}
```

---

### Example 4: Working with Tick Data

```mql5
void OnStart() {
    MqlTick ticks[];

    // Get last 500 ticks
    int copied = CopyTicks(Symbol(), ticks, COPY_TICKS_ALL, 0, 500);

    if(copied <= 0) {
        Print("No ticks received");
        return;
    }

    int buyTicks = 0;
    int sellTicks = 0;
    double totalVolume = 0;

    for(int i = 0; i < copied; i++) {
        // Count buy/sell trades
        if(ticks[i].flags & TICK_FLAG_BUY) {
            buyTicks++;
            totalVolume += ticks[i].volume;
        }
        else if(ticks[i].flags & TICK_FLAG_SELL) {
            sellTicks++;
            totalVolume += ticks[i].volume;
        }
    }

    Print("Total ticks analyzed: ", copied);
    Print("Buy ticks: ", buyTicks, " (", 100.0 * buyTicks / copied, "%)");
    Print("Sell ticks: ", sellTicks, " (", 100.0 * sellTicks / copied, "%)");
    Print("Total volume: ", totalVolume);
}
```

---

### Example 5: Custom Indicator in EA

```mql5
int g_maHandle;
int g_rsiHandle;

int OnInit() {
    // Create indicators
    g_maHandle = iMA(Symbol(), Period(), 20, 0, MODE_SMA, PRICE_CLOSE);
    g_rsiHandle = iRSI(Symbol(), Period(), 14, PRICE_CLOSE);

    if(g_maHandle == INVALID_HANDLE || g_rsiHandle == INVALID_HANDLE) {
        Print("Failed to create indicators");
        return INIT_FAILED;
    }

    return INIT_SUCCEEDED;
}

void OnTick() {
    // Check if indicators are ready
    if(BarsCalculated(g_maHandle) < 1 || BarsCalculated(g_rsiHandle) < 1) {
        return;  // Wait for calculation
    }

    // Get indicator values
    double maBuffer[];
    double rsiBuffer[];
    ArraySetAsSeries(maBuffer, true);
    ArraySetAsSeries(rsiBuffer, true);

    if(CopyBuffer(g_maHandle, 0, 0, 2, maBuffer) < 2) return;
    if(CopyBuffer(g_rsiHandle, 0, 0, 2, rsiBuffer) < 2) return;

    // Current price
    double close = iClose(Symbol(), Period(), 0);

    // Trading logic: Price above MA and RSI oversold
    if(close > maBuffer[0] && rsiBuffer[0] < 30) {
        // Potential buy signal
        Print("Buy signal: Price above MA, RSI oversold");
    }
}

void OnDeinit(const int reason) {
    // Always release indicators
    IndicatorRelease(g_maHandle);
    IndicatorRelease(g_rsiHandle);
}
```

---

## Performance Considerations

### 1. Dynamic vs Static Arrays

**Use dynamic arrays** for one-time data access:
```mql5
MqlRates rates[];  // No predefined size
CopyRates(Symbol(), Period(), 0, 100, rates);  // Auto-allocated
```

**Use static arrays** for frequent access (OnTick, OnCalculate):
```mql5
MqlRates rates[100];  // Pre-allocated
CopyRates(Symbol(), Period(), 0, 100, rates);  // No allocation overhead
```

### 2. Indicator Handles

Create indicator handles **once in OnInit()**, not in OnTick():
```mql5
// BAD - Creates new handle every tick
void OnTick() {
    int maHandle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);
    // ...
    IndicatorRelease(maHandle);
}

// GOOD - Create once, reuse
int g_maHandle;

int OnInit() {
    g_maHandle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);
    return INIT_SUCCEEDED;
}
```

### 3. Data Synchronization

Always check data availability before use:
```mql5
int copied = CopyRates(Symbol(), Period(), 0, 100, rates);
if(copied < 100) {
    Print("Insufficient data: ", copied, " bars");
    return;
}
```

### 4. Use SeriesInfoInteger

Check synchronization status for large data requests:
```mql5
bool synced = SeriesInfoInteger(Symbol(), Period(), SERIES_SYNCHRONIZED);
if(!synced) {
    Print("Data not synchronized");
    return;
}
```

---

## Best Practices

### 1. Always Release Indicators

```mql5
int maHandle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE);
// ... use indicator ...
IndicatorRelease(maHandle);  // Clean up
```

### 2. Handle Asynchronous Access

Copy functions may fail if data isn't ready:
```mql5
int copied = CopyBuffer(handle, 0, 0, 100, buffer);
if(copied <= 0) {
    int error = GetLastError();
    Print("Copy failed, error: ", error);
    // Handle error or retry
}
```

### 3. Use Timeseries Indexing Consistently

```mql5
MqlRates rates[];
double ma[];

ArraySetAsSeries(rates, true);   // Enable timeseries mode
ArraySetAsSeries(ma, true);

// Now both have index 0 = current bar
if(rates[0].close > ma[0]) {
    // Price above MA
}
```

### 4. Validate Array Sizes

```mql5
double closes[];
int copied = CopyClose(Symbol(), Period(), 0, 100, closes);

if(copied < 100) {
    Print("Expected 100 bars, got ", copied);
    return;
}

// Safe to access up to copied-1
for(int i = 0; i < copied; i++) {
    // Process closes[i]
}
```

### 5. Use Appropriate Data Types

```mql5
// Tick volume and real volume are LONG, not double
long volume = rates[0].tick_volume;

// Spread is INT, not double
int spread = rates[0].spread;
```

### 6. Optimize Data Requests

```mql5
// BAD - Multiple requests for same data
double open = iOpen(Symbol(), Period(), 0);
double high = iHigh(Symbol(), Period(), 0);
double low = iLow(Symbol(), Period(), 0);
double close = iClose(Symbol(), Period(), 0);

// GOOD - Single request
MqlRates rates[];
CopyRates(Symbol(), Period(), 0, 1, rates);
// Now access rates[0].open, rates[0].high, etc.
```

---

## See Also

### Related Documentation

- **[Technical Indicators](technical_indicators.md)** - Creating and working with built-in indicators
- **[Trading Functions](trading_functions.md)** - Order management and execution
- **[String Functions](strings.md)** - TimeToString() for formatting timeseries data
- **[Timeseries Access](timeseries_access.md)** - Deep dive into timeseries concepts

### Key Concepts

- **Indexing Direction**: Understanding reverse indexing in timeseries
- **Asynchronous Data**: Handling data synchronization and availability
- **Memory Management**: Dynamic vs static array allocation
- **Indicator Buffers**: Multi-buffer indicators (MACD, Ichimoku, etc.)
- **Cross-Timeframe Analysis**: Accessing data from multiple periods

---

**Version**: 1.0
**Last Updated**: 2025
**MQL5 Version**: 5.0+
