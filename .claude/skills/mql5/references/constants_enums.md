# Constants, Enumerations and Structures

**Source:** https://www.mql5.com/en/docs/constants

## Table of Contents

- [Overview](#overview)
- [Categories of Constants](#categories-of-constants)
  - [Chart Constants](#1-chart-constants)
  - [Objects Constants](#2-objects-constants)
  - [Indicators Constants](#3-indicators-constants)
  - [Environment State Constants](#4-environment-state-constants)
  - [Trade Constants](#5-trade-constants)
  - [Other Constants](#6-other-constants)
- [See Also](#see-also)

## Overview

To simplify program writing and make program texts more convenient for perception, MQL5 provides predefined standard constants and enumerations. Service structures are used for storing information.

Standard constants are similar to macros and are of `int` type.

## Categories of Constants

### 1. Chart Constants
Used when working with price charts: opening, navigation, setting parameters.

### 2. Objects Constants
Intended for processing graphical objects created and displayed in charts.

### 3. Indicators Constants
Used for working with standard and custom indicators.

### 4. Environment State Constants
Describe properties of:
- MQL5 programs
- Client terminal
- Financial instruments
- Current account

### 5. Trade Constants
Allow specifying various information during trading operations.

### 6. Named Constants
Predefined constants of the MQL5 language.

### 7. Data Structures
Describe data storage formats used.

### 8. Error Codes
Codes of errors and warnings describing:
- Compiler messages
- Trading server answers to trade requests

### 9. In/Out Constants
Designed for:
- Working with file functions
- Displaying messages on screen using MessageBox()

## Using Constants

Constants provide:
- **Code readability**: Named values instead of magic numbers
- **Type safety**: Enumerations provide compile-time checking
- **Maintainability**: Centralized definitions

### Example Usage

```mql5
// Using constants instead of magic numbers
int maHandle = iMA(Symbol(), PERIOD_H1, 20, 0, MODE_SMA, PRICE_CLOSE);

// Chart operations
long chartID = ChartID();
ChartSetInteger(chartID, CHART_MODE, CHART_CANDLES);

// Object creation
ObjectCreate(0, "TrendLine", OBJ_TREND, 0, time1, price1, time2, price2);
ObjectSetInteger(0, "TrendLine", OBJPROP_COLOR, clrRed);
ObjectSetInteger(0, "TrendLine", OBJPROP_WIDTH, 2);

// Trading
MqlTradeRequest request;
request.action = TRADE_ACTION_DEAL;
request.type = ORDER_TYPE_BUY;
```

## Common Enumerations

### Timeframe Enumeration
```mql5
enum ENUM_TIMEFRAMES {
    PERIOD_CURRENT,    // Current timeframe
    PERIOD_M1,         // 1 minute
    PERIOD_M5,         // 5 minutes
    PERIOD_M15,        // 15 minutes
    PERIOD_M30,        // 30 minutes
    PERIOD_H1,         // 1 hour
    PERIOD_H4,         // 4 hours
    PERIOD_D1,         // Daily
    PERIOD_W1,         // Weekly
    PERIOD_MN1         // Monthly
};
```

### Order Type Enumeration
```mql5
enum ENUM_ORDER_TYPE {
    ORDER_TYPE_BUY,            // Market buy order
    ORDER_TYPE_SELL,           // Market sell order
    ORDER_TYPE_BUY_LIMIT,      // Buy limit pending order
    ORDER_TYPE_SELL_LIMIT,     // Sell limit pending order
    ORDER_TYPE_BUY_STOP,       // Buy stop pending order
    ORDER_TYPE_SELL_STOP,      // Sell stop pending order
    ORDER_TYPE_BUY_STOP_LIMIT, // Buy stop limit order
    ORDER_TYPE_SELL_STOP_LIMIT // Sell stop limit order
};
```

### Position Type Enumeration
```mql5
enum ENUM_POSITION_TYPE {
    POSITION_TYPE_BUY,   // Long position
    POSITION_TYPE_SELL   // Short position
};
```

### Object Type Enumeration
```mql5
enum ENUM_OBJECT {
    OBJ_VLINE = 0,      // Vertical line
    OBJ_HLINE = 1,      // Horizontal line
    OBJ_TREND = 2,      // Trend line
    OBJ_RECTANGLE = 4,   // Rectangle
    OBJ_TEXT = 21,      // Text object
    OBJ_LABEL = 23,      // Text label
    // ... and many more
};
```

## Important Structures

### MqlTradeRequest
Structure for trade request:
```mql5
struct MqlTradeRequest {
    ENUM_TRADE_REQUEST_ACTIONS action;  // Trade action
    ulong                    magic;    // Expert ID
    ulong                    order;    // Order ticket
    string                   symbol;   // Symbol name
    double                   volume;   // Volume
    double                   price;    // Price
    // ... more fields
};
```

### MqlTradeResult
Structure for trade result:
```mql5
struct MqlTradeResult {
    uint   retcode;      // Return code
    ulong  order;        // Order ticket
    ulong  deal;         // Deal ticket
    double volume;       // Volume
    double price;        // Price
    // ... more fields
};
```

### MqlRates
Structure for price data:
```mql5
struct MqlRates {
    datetime time;       // Period start time
    double   open;       // Open price
    double   high;       // High price
    double   low;        // Low price
    double   close;      // Close price
    long     tick_volume; // Tick volume
    int      spread;     // Spread
    long     volume;     // Trade volume
};
```

### MqlTick
Structure for last quote data:
```mql5
struct MqlTick {
    datetime    time;          // Last price update time
    double      bid;           // Current Bid price
    double      ask;           // Current Ask price
    double      last;          // Price of the last deal (Last)
    ulong       volume;        // Volume for the current Last price
    datetime    time_msc;      // Last price update time in milliseconds
    uint        flags;         // Tick flags
    double      volume_raw;    // Original volume
};
```

## Error Codes

### Common Error Codes
```mql5
// Trade server return codes
#define TRADE_RETCODE_REQUOTE 10004  // Requote
#define TRADE_RETCODE_REJECT  10006  // Request rejected
#define TRADE_RETCODE_NO_MONEY 10019 // No money

// Runtime error codes
#define ERR_RUNTIME_ERROR     4000  // Runtime error
#define ERR_WRONG_FUNCTION_POINTER 4001  // Wrong function pointer
#define ERR_INTERNAL_ERROR    4002  // Internal error
```

## See Also

- [MQL5 Reference - Constants, Enumerations and Structures](https://www.mql5.com/en/docs/constants)
- [Trade Constants](https://www.mql5.com/en/docs/constants/tradingconstants)
- [Chart Constants](https://www.mql5.com/en/docs/constants/chartconstants)
- [Error Codes](https://www.mql5.com/en/docs/constants/errorcodes)
