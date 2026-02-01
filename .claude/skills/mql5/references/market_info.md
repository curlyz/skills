---
title: Market Information
source: https://www.mql5.com/en/docs/marketinformation
fetched: 2025-02-01
category: Market
---

# Market Information

## Table of Contents
- [Overview](#overview)
- [Symbol Management Functions](#symbol-management-functions)
- [Symbol Properties](#symbol-properties)
- [Getting Current Prices](#getting-current-prices)
- [Margin Rates](#margin-rates)
- [Trading Sessions](#trading-sessions)
- [Market Depth (DOM)](#market-depth-dom)
- [Practical Examples](#practical-examples)
- [See Also](#see-also)

## Overview

These functions are intended for receiving information about the market state, including symbol properties, prices, and market depth.

## Symbol Management Functions

### Symbol Enumeration
| Function | Description |
|----------|-------------|
| `SymbolsTotal` | Returns the number of available (selected in Market Watch or all) symbols |
| `SymbolName` | Returns the name of a specified symbol by index |
| `SymbolExist` | Checks if a symbol with a specified name exists |
| `SymbolSelect` | Selects a symbol in Market Watch or removes it |

```mql5
// Get total symbols
int totalSymbols = SymbolsTotal(true);  // true = only selected in Market Watch

// Iterate through symbols
for(int i = 0; i < SymbolsTotal(true); i++) {
    string symbolName = SymbolName(i, true);
    Print("Symbol: ", symbolName);
}

// Check if symbol exists
if(SymbolExist("EURUSD", true)) {
    Print("EURUSD is available");
}

// Add symbol to Market Watch
SymbolSelect("GOLD", true);
```

### Symbol Information Functions

| Function | Description |
|----------|-------------|
| `SymbolInfoInteger` | Returns integer/bool/datetime property of a symbol |
| `SymbolInfoDouble` | Returns double property of a symbol |
| `SymbolInfoString` | Returns string property of a symbol |
| `SymbolInfoTick` | Returns current prices in MqlTick structure |

### Symbol State
| Function | Description |
|----------|-------------|
| `SymbolIsSynchronized` | Checks if symbol data is synchronized with trade server |

## Symbol Properties

### Integer Properties (ENUM_SYMBOL_INFO_INTEGER)

```mql5
// Example usage
int digits = (int)SymbolInfoInteger(Symbol(), SYMBOL_DIGITS);
long spread = SymbolInfoInteger(Symbol(), SYMBOL_SPREAD);
bool isVisible = (bool)SymbolInfoInteger(Symbol(), SYMBOL_VISIBLE);
```

Common properties:
- `SYMBOL_DIGITS` - Number of digits after decimal point
- `SYMBOL_SPREAD` - Spread value in points
- `SYMBOL_POINT` - Point value in the quote currency
- `SYMBOL_TICKS_BOOKDEPTH` - Max depth of Market Depth
- `SYMBOL_TRADE_CALC_MODE` - Contract price calculation mode
- `SYMBOL_TRADE_MODE` - Order execution mode
- `SYMBOL_START_TIME` - First date of trading
- `SYMBOL_EXPIRATION_TIME` - Expiration date of trading
- `SYMBOL_TRADE_STOPS_LEVEL` - Minimal distance in points from price
- `SYMBOL_VISIBLE` - Symbol visibility in MarketWatch

### Double Properties (ENUM_SYMBOL_INFO_DOUBLE)

```mql5
// Example usage
double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
double point = SymbolInfoDouble(Symbol(), SYMBOL_POINT);
double contractSize = SymbolInfoDouble(Symbol(), SYMBOL_TRADE_CONTRACT_SIZE);
```

Common properties:
- `SYMBOL_BID` - Current Bid price
- `SYMBOL_ASK` - Current Ask price
- `SYMBOL_LAST` - Price of the last deal
- `SYMBOL_POINT` - Point value
- `SYMBOL_TRADE_TICK_VALUE` - Tick value
- `SYMBOL_TRADE_TICK_SIZE` - Tick size
- `SYMBOL_TRADE_CONTRACT_SIZE` - Trade contract size
- `SYMBOL_VOLUME_MIN` - Minimal volume for a deal
- `SYMBOL_VOLUME_MAX` - Maximal volume for a deal
- `SYMBOL_VOLUME_STEP` - Minimal volume change step
- `SYMBOL_MARGIN_INITIAL` - Initial margin
- `SYMBOL_MARGIN_MAINTENANCE` - Maintenance margin
- `SYMBOL_MARGIN_LONG` - Long margin rate
- `SYMBOL_MARGIN_SHORT` - Short margin rate
- `SYMBOL_SWAP_LONG` - Long swap value
- `SYMBOL_SWAP_SHORT` - Short swap value

### String Properties (ENUM_SYMBOL_INFO_STRING)

```mql5
// Example usage
string symbolName = SymbolInfoString(Symbol(), SYMBOL_NAME);
string currencyBase = SymbolInfoString(Symbol(), SYMBOL_CURRENCY_BASE);
string currencyProfit = SymbolInfoString(Symbol(), SYMBOL_CURRENCY_PROFIT);
string description = SymbolInfoString(Symbol(), SYMBOL_DESCRIPTION);
```

Common properties:
- `SYMBOL_NAME` - Symbol name
- `SYMBOL_DESCRIPTION` - Symbol description
- `SYMBOL_CURRENCY_BASE` - Base currency
- `SYMBOL_CURRENCY_PROFIT` - Profit currency
- `SYMBOL_CURRENCY_MARGIN` - Margin currency
- `SYMBOL_BANK` - Feeder source
- `SYMBOL_PATH` - Path in symbol tree

## Getting Current Prices

### Method 1: Individual Properties
```mql5
double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);

Print("Bid: ", bid, " Ask: ", ask);
```

### Method 2: Using MqlTick Structure
```mql5
MqlTick tick;
if(SymbolInfoTick(Symbol(), tick)) {
    Print("Time: ", tick.time);
    Print("Bid: ", tick.bid);
    Print("Ask: ", tick.ask);
    Print("Last: ", tick.last);
    Print("Volume: ", tick.volume);
}
```

## Margin Rates

### SymbolInfoMarginRate
Returns margin rates depending on order type and direction:

```mql5
double marginLong, marginShort, marginLongLimit, marginShortLimit;

SymbolInfoMarginRate(Symbol(), ORDER_TYPE_BUY, marginLong, marginShort);
SymbolInfoMarginRate(Symbol(), ORDER_TYPE_SELL, marginLongLimit, marginShortLimit);

Print("Margin Buy: ", marginLong);
Print("Margin Sell: ", marginShort);
```

## Trading Sessions

### SymbolInfoSessionQuote
Returns time of beginning and end of quoting sessions:

```mql5
datetime sessionStart, sessionEnd;

// Get Monday's quote session
if(SymbolInfoSessionQuote(Symbol(), MONDAY, 0, sessionStart, sessionEnd)) {
    Print("Quote session: ", TimeToString(sessionStart), " - ", TimeToString(sessionEnd));
}
```

### SymbolInfoSessionTrade
Returns time of beginning and end of trading sessions:

```mql5
datetime sessionStart, sessionEnd;

// Get Monday's trading session
if(SymbolInfoSessionTrade(Symbol(), MONDAY, 0, sessionStart, sessionEnd)) {
    Print("Trading session: ", TimeToString(sessionStart), " - ", TimeToString(sessionEnd));
}
```

## Market Depth (DOM)

### Subscribe to Market Depth
```mql5
// Open Market Depth for symbol
if(MarketBookAdd(Symbol())) {
    Print("Market Depth opened successfully");
}
```

### Unsubscribe from Market Depth
```mql5
// Close Market Depth
MarketBookRelease(Symbol());
```

### Get Market Depth Data
```mql5
MqlBookInfo bookArray[];

// Get Market Depth data
int depth = MarketBookGet(Symbol(), bookArray);

if(depth > 0) {
    for(int i = 0; i < depth; i++) {
        Print(bookArray[i].price, " ", bookArray[i].volume,
              " Type: ", bookArray[i].type);
    }
}
```

## Practical Examples

### Check Symbol Availability and Properties
```mql5
bool CheckSymbol(string symbolName) {
    if(!SymbolExist(symbolName, true)) {
        Print("Symbol ", symbolName, " does not exist");
        return false;
    }

    // Add to Market Watch if not visible
    if(!(bool)SymbolInfoInteger(symbolName, SYMBOL_VISIBLE)) {
        if(!SymbolSelect(symbolName, true)) {
            Print("Failed to add ", symbolName, " to Market Watch");
            return false;
        }
    }

    // Check if trading is allowed
    if((ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(symbolName, SYMBOL_TRADE_MODE) == SYMBOL_TRADE_MODE_DISABLED) {
        Print("Trading is disabled for ", symbolName);
        return false;
    }

    return true;
}
```

### Get Symbol Summary
```mql5
void PrintSymbolInfo(string symbolName) {
    Print("=== Symbol Info ===");
    Print("Name: ", SymbolInfoString(symbolName, SYMBOL_NAME));
    Print("Description: ", SymbolInfoString(symbolName, SYMBOL_DESCRIPTION));
    Print("Base Currency: ", SymbolInfoString(symbolName, SYMBOL_CURRENCY_BASE));
    Print("Profit Currency: ", SymbolInfoString(symbolName, SYMBOL_CURRENCY_PROFIT));
    Print("Digits: ", SymbolInfoInteger(symbolName, SYMBOL_DIGITS));
    Print("Spread: ", SymbolInfoInteger(symbolName, SYMBOL_SPREAD));
    Print("Point: ", SymbolInfoDouble(symbolName, SYMBOL_POINT));

    MqlTick tick;
    if(SymbolInfoTick(symbolName, tick)) {
        Print("Bid: ", tick.bid);
        Print("Ask: ", tick.ask);
    }
}
```

### Check Trading Conditions
```mql5
bool IsTradingAllowed(string symbolName) {
    // Check if trading is allowed
    ENUM_SYMBOL_TRADE_MODE tradeMode = (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(symbolName, SYMBOL_TRADE_MODE);
    if(tradeMode == SYMBOL_TRADE_MODE_DISABLED) {
        Print("Trading is disabled");
        return false;
    }

    // Check if trade session is open
    if(!SymbolInfoInteger(symbolName, SYMBOL_TRADE_SESSION_DEALS)) {
        Print("Trading session is closed");
        return false;
    }

    // Check if trade is allowed in terminal
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) {
        Print("Trading is disabled in terminal");
        return false;
    }

    return true;
}
```

## See Also

- [Account Information](account_info.md) - Account data
- [Trade Functions](trading_functions.md) - Trading operations
- [Timeseries Access](timeseries_access.md) - Price data access
- [Technical Indicators](technical_indicators.md) - Built-in indicators

**Official Documentation:** [MQL5 Market Information](https://www.mql5.com/en/docs/marketinformation)
