---
title: MQL4 to MQL5 Migration Guide
source: https://www.mql5.com/en/docs/migration
category: Language
priority: IMPORTANT
---

# MQL4 to MQL5 Migration Guide

## Overview

MQL5 is the evolution of MQL4 programming language. While maximally compatible with the previous generation, there are significant differences that developers need to understand when migrating programs from MQL4 to MQL5.

**Key Philosophy Changes:**
- MQL4: Order-centric (each order is separate)
- MQL5: Position-centric (orders combine into positions)
- MQL5 provides more granular control and requires explicit request for data

## Table of Contents

1. [Core Language Differences](#core-language-differences)
2. [Special Functions](#special-functions)
3. [Predefined Variables](#predefined-variables)
4. [Order and Position Management](#order-and-position-management)
5. [Timeseries Access](#timeseries-access)
6. [Technical Indicators](#technical-indicators)
7. [Custom Indicators](#custom-indicators)
8. [Common Conversion Patterns](#common-conversion-patterns)
9. [Quick Reference Table](#quick-reference-table)
10. [Common Pitfalls](#common-pitfalls)
11. [Migration Checklist](#migration-checklist)

---

## Core Language Differences

### Major Changes

1. **No `start()`, `init()`, `deinit()` functions**
   - Replaced by `OnTick()`, `OnInit()`, `OnDeinit()`
   - See [Special Functions](#special-functions) below

2. **No limit on indicator buffers**
   - MQL4 limited to 8 buffers
   - MQL5 unlimited (use responsibly)

3. **DLL loading behavior**
   - MQL5 loads DLLs immediately after loading the program
   - Not deferred until first function call

4. **Implicit type casting**
   - MQL5 supports implicit casting (even string to number)
   - Be cautious with type conversions

5. **Array indexing changes**
   - Arrays no longer default to series indexing
   - Must use `ArraySetAsSeries()` explicitly
   - Indicator buffers have different default behavior

6. **Error handling**
   - Array bounds violation terminates program critically
   - Short-circuit logical condition evaluation

---

## Special Functions

### MQL4 vs MQL5 Function Mapping

| MQL4 Function | MQL5 Function | Usage |
|--------------|---------------|-------|
| `init()` | `OnInit()` | Called on program initialization |
| `start()` | `OnStart()` (scripts)<br>`OnTick()` (EAs)<br>`OnCalculate()` (indicators) | Main execution function |
| `deinit()` | `OnDeinit(const int reason)` | Called on program deinitialization |

### Event Handler Changes

**MQL4 Expert Advisors:**
```mql4
int init()
{
    // Initialization code
    return(0);
}

int start()
{
    // Main code executed on each tick
    return(0);
}

int deinit()
{
    // Cleanup code
    return(0);
}
```

**MQL5 Expert Advisors:**
```mql5
int OnInit()
{
    // Initialization code
    return(INIT_SUCCEEDED);
}

void OnTick()
{
    // Main code executed on each tick
}

void OnDeinit(const int reason)
{
    // Cleanup code
    // Reason codes: REASON_PROGRAM, REASON_REMOVE, REASON_RECOMPILE, etc.
}
```

### Additional MQL5 Event Handlers

MQL5 introduces new event types:

```mql5
// Timer event
void OnTimer()
{
    // Code executed on timer events
}

// Trade event
void OnTrade()
{
    // Code executed when trade properties change
}

// Chart event
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
    // Keyboard, mouse, object events
}

// Depth of Market event
void OnBookEvent(const string &symbol)
{
    // Market depth changes
}
```

---

## Predefined Variables

### Removed Variables (MQL4 → MQL5)

| MQL4 | MQL5 Equivalent | Notes |
|------|----------------|-------|
| `Ask` | `SymbolInfoTick(_Symbol, last_tick); double Ask = last_tick.ask;` | Requires function call |
| `Bid` | `SymbolInfoTick(_Symbol, last_tick); double Bid = last_tick.bid;` | Requires function call |
| `Bars` | `Bars(_Symbol, _Period)` | Function, not variable |
| `Close[]` | `CopyClose()` | See Timeseries Access |
| `Open[]` | `CopyOpen()` | See Timeseries Access |
| `High[]` | `CopyHigh()` | See Timeseries Access |
| `Low[]` | `CopyLow()` | See Timeseries Access |
| `Volume[]` | `CopyTickVolume()` | See Timeseries Access |
| `Time[]` | `CopyTime()` | See Timeseries Access |

### Renamed Variables

| MQL4 | MQL5 | Notes |
|------|------|-------|
| `Digits` | `_Digits` | Underscore prefix |
| `Point` | `_Point` | Underscore prefix |

### New MQL5 Variables

```mql5
_LastError     // Last error code
_Period        // Current chart timeframe
_Symbol        // Current symbol name
_StopFlag      // Program stop flag
_UninitReason  // Deinitialization reason code
```

---

## Order and Position Management

### Fundamental Concept Change

**MQL4 (Order-Centric):**
- Each market execution creates a separate order
- Multiple orders can exist for same symbol/direction
- `OrdersTotal()` returns open positions + pending orders
- `OrderSelect()` iterates through all orders

**MQL5 (Position-Centric):**
- Orders are combined into single position per symbol
- `OrdersTotal()` returns only pending orders
- `PositionsTotal()` returns open positions
- Need separate functions for orders vs positions

### Order Management Functions

#### MQL4 OrderSend

```mql4
int OrderSend(string symbol,
              int cmd,
              double volume,
              double price,
              int slippage,
              double stoploss,
              double takeprofit,
              string comment=NULL,
              int magic=0,
              datetime expiration=0,
              color arrow_color=CLR_NONE)
```

#### MQL5 OrderSend

```mql5
bool OrderSend(const MqlTradeRequest &request,
               MqlTradeResult &result)
```

**MQL5 Trade Request Structure:**
```mql5
MqlTradeRequest request;
MqlTradeResult result;

ZeroMemory(request);
ZeroMemory(result);

request.action = TRADE_ACTION_DEAL;           // Action type
request.symbol = _Symbol;                     // Symbol
request.volume = 0.1;                         // Volume
request.type = ORDER_TYPE_BUY;                // Order type
request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
request.deviation = 10;                       // Slippage
request.magic = 123456;                       // Magic number
request.comment = "My trade";
request.type_filling = ORDER_FILLING_IOC;     // Filling mode

if(!OrderSend(request, result))
{
    Print("OrderSend failed: ", GetLastError());
}
```

### Selecting Orders/Positions

#### MQL4 - Iterate Orders
```mql4
for(int i = OrdersTotal() - 1; i >= 0; i--)
{
    if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
    {
        if(OrderSymbol() == Symbol() && OrderMagicNumber() == MyMagic)
        {
            // Process order
            double profit = OrderProfit();
            // ...
        }
    }
}
```

#### MQL5 - Iterate Positions
```mql5
for(int i = PositionsTotal() - 1; i >= 0; i--)
{
    if(PositionSelectByTicket(PositionGetTicket(i)))
    {
        if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
           PositionGetInteger(POSITION_MAGIC) == MyMagic)
        {
            // Process position
            double profit = PositionGetDouble(POSITION_PROFIT);
            // ...
        }
    }
}
```

#### MQL5 - Iterate Pending Orders
```mql5
for(int i = OrdersTotal() - 1; i >= 0; i--)
{
    ulong order_ticket = OrderGetTicket(i);
    if(order_ticket > 0)
    {
        if(OrderGetString(ORDER_SYMBOL) == _Symbol &&
           OrderGetInteger(ORDER_MAGIC) == MyMagic)
        {
            // Process pending order
            // ...
        }
    }
}
```

### Closing Orders/Positions

#### MQL4 Close Position
```mql4
if(OrderSelect(ticket, SELECT_BY_TICKET))
{
    OrderClose(OrderTicket(),
               OrderLots(),
               OrderClosePrice(),
               slippage,
               clClose);
}
```

#### MQL5 Close Position
```mql5
MqlTradeRequest request;
MqlTradeResult result;

ZeroMemory(request);
ZeroMemory(result);

request.action = TRADE_ACTION_DEAL;
request.symbol = _Symbol;
request.position = position_ticket;          // Position ticket
request.volume = PositionGetDouble(POSITION_VOLUME);
request.type = ORDER_TYPE_SELL;              // Opposite direction
request.price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
request.deviation = 10;
request.magic = MyMagic;

if(!OrderSend(request, result))
{
    Print("Failed to close position: ", GetLastError());
}
```

### Order Properties Mapping

| MQL4 | MQL5 | Description |
|------|------|-------------|
| `OrderTicket()` | `PositionGetInteger(POSITION_TICKET)` | Position ticket |
| `OrderOpenTime()` | `PositionGetInteger(POSITION_TIME)` | Open time |
| `OrderOpenPrice()` | `PositionGetDouble(POSITION_PRICE_OPEN)` | Open price |
| `OrderStopLoss()` | `PositionGetDouble(POSITION_SL)` | Stop loss |
| `OrderTakeProfit()` | `PositionGetDouble(POSITION_TP)` | Take profit |
| `OrderLots()` | `PositionGetDouble(POSITION_VOLUME)` | Volume |
| `OrderProfit()` | `PositionGetDouble(POSITION_PROFIT)` | Profit |
| `OrderSwap()` | `PositionGetDouble(POSITION_SWAP)` | Swap |
| `OrderComment()` | `PositionGetString(POSITION_COMMENT)` | Comment |
| `OrderMagicNumber()` | `PositionGetInteger(POSITION_MAGIC)` | Magic number |
| `OrderSymbol()` | `PositionGetString(POSITION_SYMBOL)` | Symbol |

---

## Timeseries Access

### Array Access Changes

**MQL4:**
```mql4
double closePrice = Close[0];  // Current bar close
double highPrice = High[1];    // Previous bar high
double openPrice = Open[2];    // 2 bars back open
```

**MQL5:**
```mql5
double closeArray[];
ArraySetAsSeries(closeArray, true);
CopyClose(_Symbol, _Period, 0, 3, closeArray);

double closePrice = closeArray[0];  // Current bar close
double highArray[];
ArraySetAsSeries(highArray, true);
CopyHigh(_Symbol, _Period, 0, 3, highArray);
double highPrice = highArray[1];    // Previous bar high

double openArray[];
ArraySetAsSeries(openArray, true);
CopyOpen(_Symbol, _Period, 0, 3, openArray);
double openPrice = openArray[2];    // 2 bars back open
```

### Copy Functions

| MQL4 Array | MQL5 Copy Function | Description |
|-----------|-------------------|-------------|
| `Open[]` | `CopyOpen(symbol, timeframe, start_pos, count, array)` | Copy open prices |
| `High[]` | `CopyHigh(symbol, timeframe, start_pos, count, array)` | Copy high prices |
| `Low[]` | `CopyLow(symbol, timeframe, start_pos, count, array)` | Copy low prices |
| `Close[]` | `CopyClose(symbol, timeframe, start_pos, count, array)` | Copy close prices |
| `Volume[]` | `CopyTickVolume(symbol, timeframe, start_pos, count, array)` | Copy tick volumes |
| `Time[]` | `CopyTime(symbol, timeframe, start_pos, count, array)` | Copy time values |

### Helper Functions for MQL4 Compatibility

```mql5
// Get close price by shift (MQL4 style)
double iCloseMQL4(string symbol, int tf, int shift)
{
    if(shift < 0) return(-1);
    double arr[];
    ENUM_TIMEFRAMES timeframe = TFMigrate(tf);
    if(CopyClose(symbol, timeframe, shift, 1, arr) > 0)
        return(arr[0]);
    else
        return(-1);
}

// Get open price by shift (MQL4 style)
double iOpenMQL4(string symbol, int tf, int shift)
{
    if(shift < 0) return(-1);
    double arr[];
    ENUM_TIMEFRAMES timeframe = TFMigrate(tf);
    if(CopyOpen(symbol, timeframe, shift, 1, arr) > 0)
        return(arr[0]);
    else
        return(-1);
}

// Get high price by shift (MQL4 style)
double iHighMQL4(string symbol, int tf, int shift)
{
    if(shift < 0) return(-1);
    double arr[];
    ENUM_TIMEFRAMES timeframe = TFMigrate(tf);
    if(CopyHigh(symbol, timeframe, shift, 1, arr) > 0)
        return(arr[0]);
    else
        return(-1);
}

// Get low price by shift (MQL4 style)
double iLowMQL4(string symbol, int tf, int shift)
{
    if(shift < 0) return(-1);
    double arr[];
    ENUM_TIMEFRAMES timeframe = TFMigrate(tf);
    if(CopyLow(symbol, timeframe, shift, 1, arr) > 0)
        return(arr[0]);
    else
        return(-1);
}

// Get bar time by shift (MQL4 style)
datetime iTimeMQL4(string symbol, int tf, int shift)
{
    if(shift < 0) return(-1);
    datetime arr[];
    ENUM_TIMEFRAMES timeframe = TFMigrate(tf);
    if(CopyTime(symbol, timeframe, shift, 1, arr) > 0)
        return(arr[0]);
    else
        return(-1);
}

// Get volume by shift (MQL4 style)
long iVolumeMQL4(string symbol, int tf, int shift)
{
    if(shift < 0) return(-1);
    long arr[];
    ENUM_TIMEFRAMES timeframe = TFMigrate(tf);
    if(CopyTickVolume(symbol, timeframe, shift, 1, arr) > 0)
        return(arr[0]);
    else
        return(-1);
}

// Timeframe migration helper
ENUM_TIMEFRAMES TFMigrate(int tf)
{
    switch(tf)
    {
        case 0:     return(PERIOD_CURRENT);
        case 1:     return(PERIOD_M1);
        case 5:     return(PERIOD_M5);
        case 15:    return(PERIOD_M15);
        case 30:    return(PERIOD_M30);
        case 60:    return(PERIOD_H1);
        case 240:   return(PERIOD_H4);
        case 1440:  return(PERIOD_D1);
        case 10080: return(PERIOD_W1);
        case 43200: return(PERIOD_MN1);
        default:    return(PERIOD_CURRENT);
    }
}
```

---

## Technical Indicators

### Function Handle Concept

**MQL4:**
```mql4
double maValue = iMA(NULL, 0, 21, 0, MODE_SMA, PRICE_CLOSE, 0);
```

**MQL5:**
```mql5
int handle = iMA(_Symbol, _Period, 21, 0, MODE_SMA, PRICE_CLOSE);
if(handle == INVALID_HANDLE)
{
    Print("Failed to create indicator handle");
    return;
}

double maBuffer[];
ArraySetAsSeries(maBuffer, true);
if(CopyBuffer(handle, 0, 0, 1, maBuffer) > 0)
{
    double maValue = maBuffer[0];
}

// Release handle when done (in OnDeinit)
IndicatorRelease(handle);
```

### Indicator Handle Creation Pattern

```mql5
// Global variable
int maHandle;

int OnInit()
{
    // Create indicator handle
    maHandle = iMA(_Symbol, _Period, 21, 0, MODE_SMA, PRICE_CLOSE);

    if(maHandle == INVALID_HANDLE)
    {
        Print("Error creating MA indicator handle: ", GetLastError());
        return(INIT_FAILED);
    }

    return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
    // Always release indicator handle
    if(maHandle != INVALID_HANDLE)
        IndicatorRelease(maHandle);
}

void OnTick()
{
    double maBuffer[];
    ArraySetAsSeries(maBuffer, true);

    // Copy last 3 values
    if(CopyBuffer(maHandle, 0, 0, 3, maBuffer) < 0)
    {
        Print("CopyBuffer failed: ", GetLastError());
        return;
    }

    double maCurrent = maBuffer[0];
    double maPrev = maBuffer[1];
    // ...
}
```

### Technical Indicator Functions Mapping

| MQL4 Function | MQL5 Function | Notes |
|---------------|---------------|-------|
| `iAC()` | `iAC()` | Returns handle, use CopyBuffer |
| `iAD()` | `iAD()` | VOLUME_TICK parameter |
| `iADX()` | `iADX()` | Returns handle |
| `iATR()` | `iATR()` | Returns handle |
| `iAO()` | `iAO()` | Returns handle |
| `iBands()` | `iBands()` | Returns handle |
| `iBearsPower()` | `iBearsPower()` | Returns handle |
| `iBullsPower()` | `iBullsPower()` | Returns handle |
| `iCCI()` | `iCCI()` | Returns handle |
| `iCustom()` | `iCustom()` | Different parameter format |
| `iDeMarker()` | `iDeMarker()` | Returns handle |
| `iEnvelopes()` | `iEnvelopes()` | Returns handle |
| `iForce()` | `iForce()` | VOLUME_TICK parameter |
| `iFractals()` | `iFractals()` | Returns handle |
| `iGator()` | `iGator()` | Returns handle |
| `iIchimoku()` | `iIchimoku()` | Returns handle |
| `iMA()` | `iMA()` | Returns handle |
| `iMACD()` | `iMACD()` | Returns handle |
| `iMFI()` | `iMFI()` | VOLUME_TICK parameter |
| `iMomentum()` | `iMomentum()` | Returns handle |
| `iOBV()` | `iOBV()` | VOLUME_TICK parameter |
| `iOsMA()` | `iOsMA()` | Returns handle |
| `iRSI()` | `iRSI()` | Returns handle |
| `iRVI()` | `iRVI()` | Returns handle |
| `iSAR()` | `iSAR()` | Returns handle |
| `iStochastic()` | `iStochastic()` | Returns handle |
| `iWPR()` | `iWPR()` | Returns handle |

### Multi-Buffer Indicators

Some indicators have multiple buffers (e.g., MACD, Stochastic, Bands):

```mql5
// MACD Example
int macdHandle = iMACD(_Symbol, _Period, 12, 26, 9, PRICE_CLOSE);

double mainBuffer[];
double signalBuffer[];
ArraySetAsSeries(mainBuffer, true);
ArraySetAsSeries(signalBuffer, true);

// Copy main line (buffer 0)
CopyBuffer(macdHandle, 0, 0, 3, mainBuffer);

// Copy signal line (buffer 1)
CopyBuffer(macdHandle, 1, 0, 3, signalBuffer);

// Stochastic Example
int stochHandle = iStochastic(_Symbol, _Period, 5, 3, 3,
                              MODE_SMA, STO_LOWHIGH);

double mainBuffer[];
double signalBuffer[];
ArraySetAsSeries(mainBuffer, true);
ArraySetAsSeries(signalBuffer, true);

// Copy main line (buffer 0)
CopyBuffer(stochHandle, 0, 0, 1, mainBuffer);

// Copy signal line (buffer 1)
CopyBuffer(stochHandle, 1, 0, 1, signalBuffer);

// Bollinger Bands Example
int bandsHandle = iBands(_Symbol, _Period, 20, 0, 2.0,
                         MODE_SMA, PRICE_CLOSE);

double baseBuffer[];
double upperBuffer[];
double lowerBuffer[];
ArraySetAsSeries(baseBuffer, true);
ArraySetAsSeries(upperBuffer, true);
ArraySetAsSeries(lowerBuffer, true);

// Base line (buffer 0 - middle band)
CopyBuffer(bandsHandle, 0, 0, 1, baseBuffer);

// Upper band (buffer 1)
CopyBuffer(bandsHandle, 1, 0, 1, upperBuffer);

// Lower band (buffer 2)
CopyBuffer(bandsHandle, 2, 0, 1, lowerBuffer);
```

---

## Custom Indicators

### Indicator Buffers

**MQL4 (max 8 buffers):**
```mql4
#property indicator_buffers 2
#property indicator_color1 Blue
#property indicator_color2 Red

double ExtMapBuffer1[];
double ExtMapBuffer2[];

int init()
{
    SetIndexBuffer(0, ExtMapBuffer1);
    SetIndexBuffer(1, ExtMapBuffer2);

    SetIndexStyle(0, DRAW_LINE);
    SetIndexStyle(1, DRAW_LINE);

    return(0);
}

int start()
{
    int counted_bars = IndicatorCounted();
    // ...

    return(0);
}
```

**MQL5 (unlimited buffers):**
```mql5
#property indicator_plots 2
#property indicator_color1 Blue
#property indicator_color2 Red

double ExtMapBuffer1[];
double ExtMapBuffer2[];

int OnInit()
{
    // Bind arrays to indicator buffers
    SetIndexBuffer(0, ExtMapBuffer1, INDICATOR_DATA);
    SetIndexBuffer(1, ExtMapBuffer2, INDICATOR_DATA);

    // Set line styles
    PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_LINE);
    PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_LINE);

    return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
    // Calculation logic
    // ...

    return(rates_total);
}
```

### Key Differences

1. **SetIndexBuffer Syntax:**
   - MQL4: `SetIndexBuffer(int index, double array[])`
   - MQL5: `SetIndexBuffer(int index, double array[], ENUM_INDEXBUFFER_TYPE type)`

2. **Calculation Function:**
   - MQL4: `start()` with `IndicatorCounted()`
   - MQL5: `OnCalculate()` with `rates_total`, `prev_calculated`

3. **Array Indexing:**
   - MQL4 indicator buffers are series arrays by default
   - MQL5 indicator buffers are NOT series arrays by default
   - Use `ArraySetAsSeries()` if needed

### Indicator Properties

| MQL4 | MQL5 | Description |
|------|------|-------------|
| `IndicatorBuffers(count)` | Not needed | No limit on buffers |
| `IndicatorCounted()` | `prev_calculated` | Parameter in OnCalculate |
| `IndicatorDigits(digits)` | `IndicatorSetInteger(INDICATOR_DIGITS, digits)` | Set precision |
| `IndicatorShortName(name)` | `IndicatorSetString(INDICATOR_SHORTNAME, name)` | Set name |
| `SetIndexArrow(index, code)` | `PlotIndexSetInteger(index, PLOT_ARROW, code)` | Set arrow code |
| `SetIndexDrawBegin(index, begin)` | `PlotIndexSetInteger(index, PLOT_DRAW_BEGIN, begin)` | Set draw begin |
| `SetIndexEmptyValue(index, value)` | `PlotIndexSetDouble(index, PLOT_EMPTY_VALUE, value)` | Empty value |
| `SetIndexLabel(index, text)` | `PlotIndexSetString(index, PLOT_LABEL, text)` | Set label |
| `SetIndexShift(index, shift)` | `PlotIndexSetInteger(index, PLOT_SHIFT, shift)` | Set shift |
| `SetIndexStyle()` | Individual `PlotIndexSetInteger()` calls | Set style |

### Drawing Styles

MQL5 offers 18 drawing styles (vs 6 in MQL4):

- `DRAW_NONE`
- `DRAW_LINE`
- `DRAW_SECTION`
- `DRAW_HISTOGRAM`
- `DRAW_ARROW`
- `DRAW_ZIGZAG`
- `DRAW_FILLING`
- `DRAW_BARS`
- `DRAW_CANDLES`
- `DRAW_COLOR_LINE`
- `DRAW_COLOR_SECTION`
- `DRAW_COLOR_HISTOGRAM`
- `DRAW_COLOR_ARROW`
- `DRAW_COLOR_ZIGZAG`
- `DRAW_COLOR_BARS`
- `DRAW_COLOR_CANDLES`
- `DRAW_COLOR_HISTOGRAM2`
- `DRAW_CUSTOM`

---

## Common Conversion Patterns

### Constants Declaration

Many MQL4 constants don't exist in MQL5. Create a helper file:

```mql5
// MQL4Constants.mqh

// Order operation types
#define OP_BUY        0  // Buy
#define OP_SELL       1  // Sell
#define OP_BUYLIMIT   2  // Pending order of BUY LIMIT type
#define OP_SELLLIMIT  3  // Pending order of SELL LIMIT type
#define OP_BUYSTOP    4  // Pending order of BUY STOP type
#define OP_SELLSTOP   5  // Pending order of SELL STOP type

// Price constants
#define MODE_OPEN     0
#define MODE_CLOSE    3
#define MODE_LOW      1
#define MODE_HIGH     2
#define MODE_VOLUME   4
#define MODE_TIME     5
#define MODE_BID      9
#define MODE_ASK      10
#define MODE_POINT    11
#define MODE_DIGITS   12

// Selection modes
#define SELECT_BY_POS 0
#define SELECT_BY_TICKET 1

// Trade modes
#define MODE_TRADES   0
#define MODE_HISTORY  1

// Other constants
#define EMPTY_VALUE 0.0
#define WHOLE_ARRAY 0
```

### Account Information

| MQL4 Function | MQL5 Equivalent |
|---------------|----------------|
| `AccountBalance()` | `AccountInfoDouble(ACCOUNT_BALANCE)` |
| `AccountCredit()` | `AccountInfoDouble(ACCOUNT_CREDIT)` |
| `AccountCompany()` | `AccountInfoString(ACCOUNT_COMPANY)` |
| `AccountCurrency()` | `AccountInfoString(ACCOUNT_CURRENCY)` |
| `AccountEquity()` | `AccountInfoDouble(ACCOUNT_EQUITY)` |
| `AccountFreeMargin()` | `AccountInfoDouble(ACCOUNT_FREEMARGIN)` |
| `AccountLeverage()` | `AccountInfoInteger(ACCOUNT_LEVERAGE)` |
| `AccountMargin()` | `AccountInfoDouble(ACCOUNT_MARGIN)` |
| `AccountName()` | `AccountInfoString(ACCOUNT_NAME)` |
| `AccountNumber()` | `AccountInfoInteger(ACCOUNT_LOGIN)` |
| `AccountProfit()` | `AccountInfoDouble(ACCOUNT_PROFIT)` |
| `AccountServer()` | `AccountInfoString(ACCOUNT_SERVER)` |
| `AccountStopoutLevel()` | `AccountInfoDouble(ACCOUNT_MARGIN_SO_SO)` |

### String Functions

| MQL4 | MQL5 | Notes |
|------|------|-------|
| `StringFind(text, match, start)` | `StringFind(string_value, match_substring, start_pos)` | Same functionality |
| `StringGetChar(text, pos)` | `StringGetCharacter(string_value, pos)` | Renamed |
| `StringLen(text)` | `StringLen(string_value)` | Same functionality |
| `StringSetChar(text, pos, value)` | `StringSetCharacter(string_var, pos, character)` | Modified behavior |
| `StringSubstr(text, start, length)` | `StringSubstr(string_value, start_pos, length)` | Same functionality |
| `StringTrimLeft(text)` | `StringTrimLeft(string_var)` | Returns int, not string |
| `StringTrimRight(text)` | `StringTrimRight(string_var)` | Returns int, not string |
| `CharToStr(code)` | `CharToString(code)` | Renamed |
| `DoubleToStr(value, digits)` | `DoubleToString(value, digits)` | Renamed |
| `StrToDouble(value)` | `StringToDouble(value)` | Renamed |
| `StrToInteger(value)` | `StringToInteger(value)` | Renamed (returns long) |
| `StrToTime(value)` | `StringToTime(value)` | Renamed |
| `TimeToStr(value, mode)` | `TimeToString(value, mode)` | Renamed |

### Date & Time Functions

| MQL4 | MQL5 | Notes |
|------|------|-------|
| `Day()` | Use `MqlDateTime` struct | Requires TimeCurrent |
| `DayOfWeek()` | Use `MqlDateTime` struct | Requires TimeCurrent |
| `Hour()` | Use `MqlDateTime` struct | Requires TimeCurrent |
| `Minute()` | Use `MqlDateTime` struct | Requires TimeCurrent |
| `Month()` | Use `MqlDateTime` struct | Requires TimeCurrent |
| `Seconds()` | Use `MqlDateTime` struct | Requires TimeCurrent |
| `Year()` | Use `MqlDateTime` struct | Requires TimeCurrent |
| `TimeCurrent()` | `TimeCurrent()` | Same |
| `TimeLocal()` | `TimeLocal()` | Same |

**MQL5 Date/Time Pattern:**
```mql5
MqlDateTime tm;
TimeCurrent(tm);
int day = tm.day;
int month = tm.mon;
int year = tm.year;
int hour = tm.hour;
int minute = tm.min;
// ...
```

---

## Quick Reference Table

### Critical Function Mappings

| Category | MQL4 | MQL5 |
|----------|------|------|
| **Entry Points** | `init()` | `OnInit()` |
| | `start()` | `OnTick()` (EA) / `OnCalculate()` (indicator) / `OnStart()` (script) |
| | `deinit()` | `OnDeinit(reason)` |
| **Predefined Variables** | `Ask` | `SymbolInfoTick()` |
| | `Bid` | `SymbolInfoTick()` |
| | `Bars` | `Bars()` |
| | `Digits` | `_Digits` |
| | `Point` | `_Point` |
| **Timeseries** | `Close[i]` | `CopyClose()` |
| | `Open[i]` | `CopyOpen()` |
| | `High[i]` | `CopyHigh()` |
| | `Low[i]` | `CopyLow()` |
| | `Time[i]` | `CopyTime()` |
| | `Volume[i]` | `CopyTickVolume()` |
| **Trading** | `OrderSend()` | `OrderSend(request, result)` |
| | `OrderSelect()` | `PositionSelect()` / `OrderSelect()` |
| | `OrdersTotal()` | `PositionsTotal()` / `OrdersTotal()` |
| | `OrderClose()` | Trade request with `TRADE_ACTION_DEAL` |
| | `OrderModify()` | Trade request with `TRADE_ACTION_MODIFY` |
| **Indicators** | `iMA()` returns value | `iMA()` returns handle |
| | All `iXXX()` functions | Return handle, use `CopyBuffer()` |
| **Indicator Buffers** | `SetIndexBuffer(index, array)` | `SetIndexBuffer(index, array, type)` |
| | `IndicatorCounted()` | `prev_calculated` parameter |
| **Error Handling** | `GetLastError()` | `GetLastError()` |
| **Account Info** | `AccountBalance()` | `AccountInfoDouble(ACCOUNT_BALANCE)` |
| | `AccountEquity()` | `AccountInfoDouble(ACCOUNT_EQUITY)` |
| | `AccountProfit()` | `AccountInfoDouble(ACCOUNT_PROFIT)` |

---

## Common Pitfalls

### 1. Forgetting ArraySetAsSeries

**Problem:** Timeseries data not in expected order.

```mql5
double closeArray[];
CopyClose(_Symbol, _Period, 0, 10, closeArray);

// WRONG: closeArray[0] is OLDEST bar, not current
double currentClose = closeArray[0];  // Incorrect!

// CORRECT: Set as series first
ArraySetAsSeries(closeArray, true);
double currentClose = closeArray[0];  // Now correct
```

### 2. Not Releasing Indicator Handles

**Problem:** Memory leaks and resource exhaustion.

```mql5
// WRONG: Creating new handle every tick
void OnTick()
{
    int handle = iMA(_Symbol, _Period, 20, 0, MODE_SMA, PRICE_CLOSE);
    double buf[];
    CopyBuffer(handle, 0, 0, 1, buf);
    // Handle not released!
}

// CORRECT: Create once in OnInit, release in OnDeinit
int maHandle;

int OnInit()
{
    maHandle = iMA(_Symbol, _Period, 20, 0, MODE_SMA, PRICE_CLOSE);
    return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
    if(maHandle != INVALID_HANDLE)
        IndicatorRelease(maHandle);
}

void OnTick()
{
    double buf[];
    CopyBuffer(maHandle, 0, 0, 1, buf);
}
```

### 3. Confusing Orders and Positions

**Problem:** Trying to iterate positions using `OrdersTotal()`.

```mql5
// WRONG: OrdersTotal() doesn't include open positions
for(int i = OrdersTotal() - 1; i >= 0; i--)
{
    // This only gets pending orders, not open positions!
}

// CORRECT: Use PositionsTotal() for open positions
for(int i = PositionsTotal() - 1; i >= 0; i--)
{
    if(PositionSelectByTicket(PositionGetTicket(i)))
    {
        // Process position
    }
}
```

### 4. Invalid Handle Usage

**Problem:** Not checking if indicator handle creation succeeded.

```mql5
// WRONG: No error checking
int handle = iMA(_Symbol, _Period, 20, 0, MODE_SMA, PRICE_CLOSE);
CopyBuffer(handle, 0, 0, 1, buf);  // May crash if handle invalid!

// CORRECT: Always check handles
int handle = iMA(_Symbol, _Period, 20, 0, MODE_SMA, PRICE_CLOSE);
if(handle == INVALID_HANDLE)
{
    Print("Failed to create indicator handle: ", GetLastError());
    return;
}
```

### 5. Hardcoded Timeframe Values

**Problem:** Numerical timeframe values differ between MQL4 and MQL5.

```mql5
// WRONG: Using MQL4 numeric values directly
// In MQL4: PERIOD_H1 = 60
// In MQL5: PERIOD_H1 = 16385 (not equal to minutes!)

// CORRECT: Use proper ENUM_TIMEFRAMES
ENUM_TIMEFRAMES tf = PERIOD_H1;  // Use enum constants
```

### 6. Missing Trade Request Initialization

**Problem:** Using uninitialized trade request structure.

```mql5
// WRONG: Structure contains garbage data
MqlTradeRequest request;
request.action = TRADE_ACTION_DEAL;
// Other fields may contain random values!

// CORRECT: Always zero-initialize
MqlTradeRequest request;
MqlTradeResult result;
ZeroMemory(request);
ZeroMemory(result);

request.action = TRADE_ACTION_DEAL;
// Now set required fields
```

### 7. Incorrect Filling Mode

**Problem:** Order rejected due to wrong filling type.

```mql5
// Research correct filling mode for your broker
request.type_filling = ORDER_FILLING_FOK;     // Fill or Kill
// or
request.type_filling = ORDER_FILLING_IOC;     // Immediate or Cancel
// or
request.type_filling = ORDER_FILLING_RETURN;  // Return (partial fill allowed)
```

### 8. Not Checking Return Values

**Problem:** Assuming all functions succeed.

```mql5
// WRONG: Ignoring return values
CopyBuffer(handle, 0, 0, 100, buf);
for(int i = 0; i < 100; i++)
{
    // May use uninitialized data!
}

// CORRECT: Always check return values
int copied = CopyBuffer(handle, 0, 0, 100, buf);
if(copied <= 0)
{
    Print("CopyBuffer failed: ", GetLastError());
    return;
}
for(int i = 0; i < copied; i++)
{
    // Process only valid data
}
```

---

## Migration Checklist

### Phase 1: Preparation

- [ ] Read through MQL5 documentation on trading functions
- [ ] Understand position-based vs order-based concepts
- [ ] Review your MQL4 code structure and dependencies
- [ ] Create backup of original MQL4 code
- [ ] Set up MQL5 development environment

### Phase 2: Structure Changes

- [ ] Rename `init()` → `OnInit()`
- [ ] Rename `start()` → `OnTick()` (EA) or `OnCalculate()` (indicator)
- [ ] Rename `deinit()` → `OnDeinit(const int reason)`
- [ ] Update function return types (int → void for most)

### Phase 3: Variable Migration

- [ ] Replace `Ask`/`Bid` with `SymbolInfoTick()` calls
- [ ] Replace `Bars` with `Bars()` function
- [ ] Update `Digits` → `_Digits`, `Point` → `_Point`
- [ ] Replace array access (`Close[i]`, etc.) with `Copy*()` functions
- [ ] Add `ArraySetAsSeries()` for timeseries arrays

### Phase 4: Trading Logic

- [ ] Separate order logic from position logic
- [ ] Rewrite `OrderSend()` to use MqlTradeRequest structure
- [ ] Update order iteration (use `PositionsTotal()` for positions)
- [ ] Update order closing logic
- [ ] Add proper error checking for all trade operations
- [ ] Set correct filling modes for orders

### Phase 5: Indicators

- [ ] Create indicator handles in `OnInit()`
- [ ] Release handles in `OnDeinit()`
- [ ] Replace direct indicator calls with handle + `CopyBuffer()` pattern
- [ ] Update multi-buffer indicators (MACD, Stochastic, etc.)
- [ ] Verify buffer indexing (0 vs 1-based)

### Phase 6: Custom Indicators

- [ ] Update indicator buffer declarations
- [ ] Change `SetIndexBuffer()` calls to include `INDICATOR_DATA` type
- [ ] Replace `IndicatorCounted()` with `prev_calculated` parameter
- [ ] Update drawing styles and properties
- [ ] Test with `ArraySetAsSeries()` if needed

### Phase 7: Testing

- [ ] Compile with zero errors and warnings
- [ ] Test in Strategy Tester
- [ ] Verify indicator values match original
- [ ] Test trade operations on demo account
- [ ] Check memory usage (no handle leaks)
- [ ] Verify error handling works correctly
- [ ] Test edge cases (disconnections, re-initialization)

### Phase 8: Optimization

- [ ] Profile code for performance
- [ ] Minimize unnecessary `Copy*()` calls
- [ ] Optimize indicator buffer usage
- [ ] Reduce string operations in hot paths
- [ ] Review and optimize trade logic

---

## See Also

- [Trading Functions](trading_functions.md) - MQL5 trading operations
- [Timeseries Access](timeseries_functions.md) - Accessing price data
- [Custom Indicators](custom_indicators.md) - Creating indicators
- [Account Information](account_info.md) - Account data functions
- [Standard Constants](standard_constants.md) - MQL5 constants reference

## Additional Resources

- [Official MQL5 Migration Guide](https://www.mql5.com/en/docs/migration)
- [MQL5 Reference](https://www.mql5.com/en/docs)
- [Forum: MQL4 to MQL5](https://www.mql5.com/en/forum)

---

## Notes

- This guide focuses on the most common migration scenarios
- Some advanced MQL4 patterns may require complete redesign in MQL5
- Always test migrated code thoroughly before live trading
- Consider using the MQL4 compatibility layer for simple indicators
