# Trade - MQL5 Reference

Complete reference for trade operations in MQL5, including OrderSend, OrderCheck, CTrade class, and trade constants.

## Table of Contents

- [Overview](#overview)
- [Trade Functions](#trade-functions)
  - [OrderSend](#ordersend)
  - [OrderCheck](#ordercheck)
  - [OrderSendAsync](#ordersendasync)
- [CTrade Class](#ctrade-class)
- [Trade Structures](#trade-structures)
- [Trade Constants](#trade-constants)
- [Usage Examples](#usage-examples)
- [Best Practices](#best-practices)

---

## Overview

MQL5 provides multiple ways to execute trading operations:

1. **Low-level functions** - `OrderSend()`, `OrderCheck()`, `OrderSendAsync()` for direct trade server communication
2. **High-level class** - `CTrade` class for simplified trading operations

### Trading Workflow

```
1. Check Trading Permissions
   ↓
2. Prepare Trade Request
   ↓
3. Validate Request (OrderCheck)
   ↓
4. Send Request (OrderSend)
   ↓
5. Process Result
```

---

## Trade Functions

### OrderSend

Sends a trade request to the server for executing trade operations.

#### Syntax

```mql5
bool OrderSend(
    MqlTradeRequest&  request,  // Trade request structure
    MqlTradeResult&   result    // Trade result structure
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `request` | MqlTradeRequest& | Pointer to structure describing the trade activity |
| `result` | MqlTradeResult& | Pointer to structure describing the result of trade operation |

#### Return Value

Returns `true` if the request was successfully sent to the server. The actual result of the trade operation is placed in the `result` structure.

#### Example

```mql5
//--- value for ORDER_MAGIC
input long order_magic = 55555;

void OnStart()
{
    // Make sure that the account is demo
    if(AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_REAL)
    {
        Alert("Script operation is not allowed on a live account!");
        return;
    }

    // Prepare trade request
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;        // Instant execution
    request.symbol = _Symbol;                   // Symbol
    request.volume = 0.1;                       // Volume in lots
    request.type = ORDER_TYPE_BUY;              // Order type
    request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK); // Price
    request.deviation = 5;                      // Deviation
    request.magic = order_magic;                // Magic number
    request.comment = "Expert Advisor trade";

    // Send trade request
    if(OrderSend(request, result))
    {
        Print("Trade successful: ", result.comment);
        Print("Deal ticket: ", result.deal);
        Print("Order ticket: ", result.order);
    }
    else
    {
        Print("Trade failed: ", result.comment);
        Print("Return code: ", result.retcode);
    }
}
```

---

### OrderCheck

Checks if there are enough funds to execute a required trade operation.

#### Syntax

```mql5
bool OrderCheck(
    MqlTradeRequest&      request,  // Trade request structure
    MqlTradeCheckResult&  result    // Check result structure
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `request` | MqlTradeRequest& | Pointer to structure describing the required trade action |
| `result` | MqlTradeCheckResult& | Pointer to structure where check result will be placed |

#### Return Value

Returns `true` if the trade request passed validation. Returns `false` if the request has errors.

#### MqlTradeCheckResult Structure

| Field | Type | Description |
|-------|------|-------------|
| `retcode` | uint | Return code containing information about errors |
| `balance` | double | Balance value after trade operation execution |
| `equity` | double | Equity value after trade operation execution |
| `profit` | double | Floating profit after trade operation execution |
| `margin` | double | Margin required for the trade operation |
| `margin_free` | double | Free equity remaining after execution |
| `margin_level` | double | Margin level after execution |
| `comment` | string | Comment to the reply code, error description |

#### Example

```mql5
#define DEVIATION     5         // Allowed deviation from price
#define VOLUME        1.0       // Order volume
#define EXPERT_MAGIC  123       // MagicNumber
#define DIRECTION     ORDER_TYPE_BUY

void OnStart()
{
    MqlTradeRequest request = {};
    MqlTradeCheckResult check = {};
    MqlTradeResult result = {};

    // Prepare trade request parameters
    PrepareRequest(_Symbol, DIRECTION, VOLUME, request);

    // Check trade request parameters
    ResetLastError();
    bool res = OrderCheck(request, check);

    if(!res)
    {
        PrintFormat("Trade request verification failed with error %d", GetLastError());
        PrintFormat("Server retcode: %u, comment: %s", check.retcode, check.comment);
        return;
    }

    // Trade request check was successful
    Print("Trade request verification successful");
    PrintFormat("Margin required: %.*f", 2, check.margin);
    PrintFormat("Margin free: %.*f", 2, check.margin_free);

    // Send trade request
    if(!OrderSend(request, result))
        Print("OrderSend error ", GetLastError());

    // Information about the operation
    PrintFormat("Trade result: retcode=%u, deal=%I64u, order=%I64u",
                result.retcode, result.deal, result.order);
}

void PrepareRequest(const string symbol, const ENUM_ORDER_TYPE order_type,
                    const double volume, MqlTradeRequest &request)
{
    double price = (DIRECTION == ORDER_TYPE_BUY) ?
                   SymbolInfoDouble(Symbol(), SYMBOL_ASK) :
                   SymbolInfoDouble(Symbol(), SYMBOL_BID);

    request.action = TRADE_ACTION_DEAL;
    request.symbol = symbol;
    request.volume = volume;
    request.type = (DIRECTION != ORDER_TYPE_BUY) ? ORDER_TYPE_SELL : DIRECTION;
    request.price = price;
    request.deviation = DEVIATION;
    request.magic = EXPERT_MAGIC;
}
```

---

### OrderSendAsync

Sends a trade request to the server asynchronously without waiting for the server's response.

#### Syntax

```mql5
bool OrderSendAsync(
    MqlTradeRequest&  request,  // Trade request structure
    MqlTradeResult&   result    // Trade result structure
);
```

#### Parameters

Same as `OrderSend()`.

#### Return Value

Returns `true` if the request was successfully sent. The actual result will be delivered later through the `OnTrade()` or `OnTradeTransaction()` handlers.

#### Example

```mql5
void SendTradeAsync()
{
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = 0.1;
    request.type = ORDER_TYPE_BUY;
    request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    request.deviation = 5;
    request.magic = 12345;

    // Send asynchronously - don't wait for result
    if(OrderSendAsync(request, result))
    {
        Print("Async trade request sent");
        // Result will be processed in OnTradeTransaction()
    }
    else
    {
        Print("Failed to send async request");
    }
}

// Process the async result
void OnTradeTransaction(const MqlTradeTransaction& trans,
                        const MqlTradeRequest& request,
                        const MqlTradeResult& result)
{
    if(trans.type == TRADE_TRANSACTION_DEAL_ADD)
    {
        Print("Deal executed: ", trans.deal);
        Print("Result: ", result.retcode, " - ", result.comment);
    }
}
```

---

## CTrade Class

The `CTrade` class provides a high-level, object-oriented interface for trading operations in MQL5.

### Include

```mql5
#include <Trade/Trade.mqh>
```

### Class Hierarchy

```
CObject
    └── CTrade
```

### Creating a CTrade Object

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

int OnInit()
{
    // Set trade parameters
    trade.SetExpertMagicNumber(12345);
    trade.SetDeviationInPoints(10);
    trade.SetTypeFilling(ORDER_FILLING_IOC);

    return(INIT_SUCCEEDED);
}
```

### Methods Overview

#### Configuration Methods

| Method | Description |
|--------|-------------|
| `LogLevel(ENUM_LOG_LEVEL log_level)` | Sets logging level |
| `SetExpertMagicNumber(ulong magic)` | Sets the expert ID (magic number) |
| `SetDeviationInPoints(ulong deviation)` | Sets allowed deviation in points |
| `SetTypeFilling(ENUM_ORDER_TYPE_FILLING filling)` | Sets filling type of the order |
| `SetTypeFillingBySymbol()` | Sets filling type according to symbol settings |
| `SetAsyncMode(bool async_mode=true)` | Sets asynchronous mode for trade operations |
| `SetMarginMode()` | Sets margin calculation mode |

#### Order Operations

| Method | Description |
|--------|-------------|
| `OrderOpen(...)` | Places a pending order with specified parameters |
| `OrderModify(...)` | Modifies pending order parameters |
| `OrderDelete(...)` | Deletes a pending order |

#### Position Operations

| Method | Description |
|--------|-------------|
| `PositionOpen(...)` | Opens a position with specified parameters |
| `PositionModify(...)` | Modifies position parameters |
| `PositionClose(...)` | Closes a position |
| `PositionClosePartial(...)` | Partially closes a position |
| `PositionCloseBy(...)` | Closes a position by an opposite position |

#### Convenience Methods

| Method | Description |
|--------|-------------|
| `Buy(...)` | Opens a long position |
| `Sell(...)` | Opens a short position |
| `BuyLimit(...)` | Places a Buy Limit order |
| `BuyStop(...)` | Places a Buy Stop order |
| `SellLimit(...)` | Places a Sell Limit order |
| `SellStop(...)` | Places a Sell Stop order |

### Detailed Method Signatures

#### PositionOpen

```mql5
bool PositionOpen(
    const string symbol,              // Symbol
    ENUM_ORDER_TYPE order_type,       // Order type
    double volume,                    // Volume
    double price,                     // Open price
    double sl,                        // Stop Loss
    double tp,                        // Take Profit
    const string comment = ""         // Comment
);
```

#### PositionClose

```mql5
bool PositionClose(
    const string symbol,              // Symbol
    ulong deviation = ULONG_MAX       // Deviation
);
```

Or by ticket:

```mql5
bool PositionClose(
    ulong ticket,                     // Position ticket
    ulong deviation = ULONG_MAX       // Deviation
);
```

#### Buy

```mql5
bool Buy(
    double volume,                    // Volume
    const string symbol = NULL,       // Symbol
    double price = 0.0,               // Price (0 = current ask)
    double sl = 0.0,                  // Stop Loss
    double tp = 0.0,                  // Take Profit
    const string comment = ""         // Comment
);
```

#### Sell

```mql5
bool Sell(
    double volume,                    // Volume
    const string symbol = NULL,       // Symbol
    double price = 0.0,               // Price (0 = current bid)
    double sl = 0.0,                  // Stop Loss
    double tp = 0.0,                  // Take Profit
    const string comment = ""         // Comment
);
```

### Access to Request Parameters

The CTrade class provides methods to access the last request parameters:

| Method | Description |
|--------|-------------|
| `Request()` | Gets copy of last request structure |
| `RequestAction()` | Gets trade operation type |
| `RequestMagic()` | Gets magic number |
| `RequestSymbol()` | Gets symbol name |
| `RequestVolume()` | Gets trade volume |
| `RequestPrice()` | Gets price |
| `RequestSL()` | Gets Stop Loss |
| `RequestTP()` | Gets Take Profit |
| `RequestComment()` | Gets comment |

### Access to Result Parameters

| Method | Description |
|--------|-------------|
| `ResultRetcode()` | Gets return code |
| `ResultRetcodeDescription()` | Gets return code description |
| `ResultDeal()` | Gets deal ticket |
| `ResultOrder()` | Gets order ticket |
| `ResultVolume()` | Gets deal/order volume |
| `ResultPrice()` | Gets confirmed price |
| `ResultComment()` | Gets broker comment |

### CTrade Examples

#### Simple Buy/Sell

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

int OnInit()
{
    trade.SetExpertMagicNumber(12345);
    return(INIT_SUCCEEDED);
}

void OnTick()
{
    // Buy condition
    if(BuySignal())
    {
        double volume = 0.1;
        double sl = Ask() - 100 * _Point;
        double tp = Ask() + 200 * _Point;

        if(trade.Buy(volume, _Symbol, 0, sl, tp, "Buy signal"))
        {
            Print("Buy position opened: ", trade.ResultOrder());
        }
        else
        {
            Print("Buy failed: ", trade.ResultRetcode(), " - ",
                  trade.ResultRetcodeDescription());
        }
    }

    // Sell condition
    if(SellSignal())
    {
        double volume = 0.1;
        double sl = Bid() + 100 * _Point;
        double tp = Bid() - 200 * _Point;

        if(trade.Sell(volume, _Symbol, 0, sl, tp, "Sell signal"))
        {
            Print("Sell position opened: ", trade.ResultOrder());
        }
        else
        {
            Print("Sell failed: ", trade.ResultRetcode(), " - ",
                  trade.ResultRetcodeDescription());
        }
    }
}
```

#### Position Management

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

void ManagePositions()
{
    // Close all profitable positions
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetDouble(POSITION_PROFIT) > 0)
            {
                if(PositionGetString(POSITION_SYMBOL) == _Symbol)
                {
                    ulong ticket = PositionGetInteger(POSITION_TICKET);

                    if(trade.PositionClose(ticket))
                    {
                        Print("Closed position ", ticket,
                              " profit: ", PositionGetDouble(POSITION_PROFIT));
                    }
                }
            }
        }
    }
}

void ModifyStopLoss()
{
    // Modify stop loss for all positions
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetString(POSITION_SYMBOL) == _Symbol)
            {
                ulong ticket = PositionGetInteger(POSITION_TICKET);
                double currentSL = PositionGetDouble(POSITION_SL);
                double newSL = CalculateTrailingStop();

                if(trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP)))
                {
                    Print("Modified SL for position ", ticket);
                }
            }
        }
    }
}
```

#### Asynchronous Trading

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

int OnInit()
{
    trade.SetExpertMagicNumber(54321);
    trade.SetAsyncMode(true);  // Enable async mode
    return(INIT_SUCCEEDED);
}

void OnTick()
{
    static datetime lastTradeTime = 0;

    // Limit trading frequency
    if(TimeCurrent() - lastTradeTime < 60)
        return;

    if(StrongSignal())
    {
        if(trade.Buy(0.1, _Symbol, 0, 0, 0, "Async buy"))
        {
            lastTradeTime = TimeCurrent();
            Print("Async buy sent");
        }
    }
}

// Process async results
void OnTradeTransaction(const MqlTradeTransaction& trans,
                        const MqlTradeRequest& request,
                        const MqlTradeResult& result)
{
    if(trans.type == TRADE_TRANSACTION_DEAL_ADD)
    {
        Print("Deal executed asynchronously");
        Print("Deal: ", trans.deal);
        Print("Volume: ", trans.volume);
        Print("Price: ", trans.price);
    }

    if(trans.type == TRADE_TRANSACTION_REQUEST)
    {
        if(request.magic == trade.RequestExpertMagicNumber())
        {
            Print("Trade request processed");
            Print("Retcode: ", result.retcode);
        }
    }
}
```

---

## Trade Structures

### MqlTradeRequest

Describes the trade request parameters.

```mql5
struct MqlTradeRequest
{
    ENUM_TRADE_REQUEST_ACTIONS action;       // Trade action
    ulong magic;                              // Expert ID (magic number)
    ulong order;                              // Order ticket
    string symbol;                            // Symbol name
    double volume;                            // Volume
    double price;                             // Price
    double stoplimit;                         // StopLimit level
    double sl;                                // Stop Loss
    double tp;                                // Take Profit
    ulong deviation;                          // Deviation
    ENUM_ORDER_TYPE type;                     // Order type
    ENUM_ORDER_TYPE_FILLING type_filling;     // Filling type
    ENUM_ORDER_TYPE_TIME type_time;           // Order expiration type
    datetime expiration;                      // Order expiration
    string comment;                           // Comment
    ulong position;                           // Position ticket
    ulong position_by;                        // Opposite position ticket
};
```

### MqlTradeResult

Describes the result of a trade request execution.

```mql5
struct MqlTradeResult
{
    uint retcode;                             // Return code
    ulong deal;                               // Deal ticket
    ulong order;                              // Order ticket
    double volume;                            // Deal/order volume
    double price;                             // Confirmed price
    double bid;                               // Current bid price (requote)
    double ask;                               // Current ask price (requote)
    string comment;                           // Broker comment
    ulong request_id;                         // Request ID (for async)
    int retcode_external;                     // External return code
};
```

### MqlTradeCheckResult

Describes the result of checking a trade request.

```mql5
struct MqlTradeCheckResult
{
    uint retcode;                             // Return code
    double balance;                           // Balance after execution
    double equity;                            // Equity after execution
    double profit;                            // Floating profit
    double margin;                            // Required margin
    double margin_free;                       // Free margin after execution
    double margin_level;                      // Margin level after execution
    string comment;                           // Error description
};
```

---

## Trade Constants

### ENUM_TRADE_REQUEST_ACTIONS

Trade operation types used in MqlTradeRequest.action.

| Identifier | Description |
|------------|-------------|
| `TRADE_ACTION_DEAL` | Place a market order for instant execution |
| `TRADE_ACTION_PENDING` | Place a pending order |
| `TRADE_ACTION_SLTP` | Modify Stop Loss and Take Profit |
| `TRADE_ACTION_MODIFY` | Modify pending order parameters |
| `TRADE_ACTION_REMOVE` | Delete pending order |
| `TRADE_ACTION_CLOSE_BY` | Close a position by an opposite position |

### ENUM_ORDER_TYPE

Order types.

| Identifier | Description |
|------------|-------------|
| `ORDER_TYPE_BUY` | Buy (market order) |
| `ORDER_TYPE_SELL` | Sell (market order) |
| `ORDER_TYPE_BUY_LIMIT` | Buy Limit (pending order below current price) |
| `ORDER_TYPE_SELL_LIMIT` | Sell Limit (pending order above current price) |
| `ORDER_TYPE_BUY_STOP` | Buy Stop (pending order above current price) |
| `ORDER_TYPE_SELL_STOP` | Sell Stop (pending order below current price) |
| `ORDER_TYPE_BUY_STOP_LIMIT` | Buy Stop Limit (limit order placed when Stop is activated) |
| `ORDER_TYPE_SELL_STOP_LIMIT` | Sell Stop Limit (limit order placed when Stop is activated) |
| `ORDER_TYPE_CLOSE_BY` | Close by opposite position |

### ENUM_ORDER_TYPE_FILLING

Order filling types.

| Identifier | Description |
|------------|-------------|
| `ORDER_FILLING_FOK` | Fill or Kill - execute entire volume immediately or cancel |
| `ORDER_FILLING_IOC` | Immediate or Cancel - execute available volume immediately |
| `ORDER_FILLING_RETURN` | Return - allows partial execution, returns remainder |

### ENUM_ORDER_TYPE_TIME

Order expiration types.

| Identifier | Description |
|------------|-------------|
| `ORDER_TIME_GTC` | Good Till Cancelled - order valid until cancelled |
| `ORDER_TIME_DAY` | Day order - valid until end of trading day |
| `ORDER_TIME_SPECIFIED` | Specified date - order valid until expiration time |
| `ORDER_TIME_SPECIFIED_DAY` | Specified day - order valid until specified day |

### ENUM_TRADE_RETURN_CODES

Trade server return codes.

| Code | Description |
|------|-------------|
| 10004 | Requote |
| 10006 | Request rejected |
| 10007 | Request canceled by trader |
| 10010 | Only partial execution |
| 10011 | Trade error |
| 10012 | Request timeout |
| 10013 | Invalid request |
| 10014 | Invalid volume |
| 10015 | Invalid price |
| 10016 | Invalid stops |
| 10017 | Trade disabled |
| 10018 | Market closed |
| 10019 | Insufficient funds |
| 10020 | Prices changed |
| 10021 | No quotes |
| 10022 | Invalid expiration |
| 10023 | Order state changed |
| 10024 | Too many requests |
| 10025 | No changes |
| 10026 | Autotrading disabled |
| 10027 | Autotrading disabled by client |
| 10028 | Request blocked (too many requests) |
| 10029 | Connection lost |
| 10030 | Only for real accounts |
| 10031 | Position limit reached |
| 10032 | Pending order limit |
| 10033 | Volume limit |
| 10034 | Position prohibited |
| 10035 | Close by opposite prohibited |
| 10036 | Close by symbol prohibited |
| 10038 | Close by market prohibited |

---

## Usage Examples

### Complete Trading System Example

```mql5
//+------------------------------------------------------------------+
//|                                                 ExpertAdvisor.mq5 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Your Name"
#property link      "https://www.yourwebsite.com"
#property version   "1.00"

#include <Trade/Trade.mqh>

// Input parameters
input double RiskPercent = 1.0;           // Risk per trade (%)
input int StopLossPoints = 500;           // Stop Loss (points)
input int TakeProfitPoints = 1000;        // Take Profit (points)
input ulong MagicNumber = 12345;          // Magic Number
input double LotSize = 0.1;               // Fixed lot size

// Global objects
CTrade trade;

//+------------------------------------------------------------------+
//| Expert initialization function                                     |
//+------------------------------------------------------------------+
int OnInit()
{
    // Configure trade object
    trade.SetExpertMagicNumber(MagicNumber);
    trade.SetDeviationInPoints(10);
    trade.SetTypeFilling(ORDER_FILLING_IOC);
    trade.SetAsyncMode(false);

    Print("Expert Advisor initialized");
    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                   |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    Print("Expert Advisor deinitialized");
}

//+------------------------------------------------------------------+
//| Expert tick function                                               |
//+------------------------------------------------------------------+
void OnTick()
{
    // Check if trading is allowed
    if(!IsTradingAllowed())
        return;

    // Check if we already have a position
    if(HasOpenPosition())
        return;

    // Get market data
    double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

    // Simple moving average crossover strategy
    int fastMAHandle = iMA(_Symbol, PERIOD_CURRENT, 10, 0, MODE_SMA, PRICE_CLOSE);
    int slowMAHandle = iMA(_Symbol, PERIOD_CURRENT, 20, 0, MODE_SMA, PRICE_CLOSE);

    double fastMA[], slowMA[];
    ArraySetAsSeries(fastMA, true);
    ArraySetAsSeries(slowMA, true);

    if(CopyBuffer(fastMAHandle, 0, 0, 2, fastMA) < 2) return;
    if(CopyBuffer(slowMAHandle, 0, 0, 2, slowMA) < 2) return;

    // Buy signal: fast MA crosses above slow MA
    if(fastMA[1] < slowMA[1] && fastMA[0] > slowMA[0])
    {
        double sl = ask - StopLossPoints * _Point;
        double tp = ask + TakeProfitPoints * _Point;

        if(trade.Buy(LotSize, _Symbol, ask, sl, tp, "MA Crossover Buy"))
        {
            Print("Buy order placed: ", trade.ResultOrder());
        }
        else
        {
            Print("Buy failed: ", trade.ResultRetcodeDescription());
        }
    }

    // Sell signal: fast MA crosses below slow MA
    if(fastMA[1] > slowMA[1] && fastMA[0] < slowMA[0])
    {
        double sl = bid + StopLossPoints * _Point;
        double tp = bid - TakeProfitPoints * _Point;

        if(trade.Sell(LotSize, _Symbol, bid, sl, tp, "MA Crossover Sell"))
        {
            Print("Sell order placed: ", trade.ResultOrder());
        }
        else
        {
            Print("Sell failed: ", trade.ResultRetcodeDescription());
        }
    }
}

//+------------------------------------------------------------------+
//| Check if trading is allowed                                        |
//+------------------------------------------------------------------+
bool IsTradingAllowed()
{
    // Check account trading permissions
    if(!(bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))
    {
        Print("Trading not allowed for this account");
        return false;
    }

    // Check EA trading permissions
    if(!(bool)AccountInfoInteger(ACCOUNT_TRADE_EXPERT))
    {
        Print("Expert Advisors not allowed to trade");
        return false;
    }

    // Check if auto trading is enabled in terminal
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
    {
        Print("Auto trading disabled in terminal");
        return false;
    }

    // Check if market is open
    if(!SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE))
    {
        Print("Market is closed for ", _Symbol);
        return false;
    }

    return true;
}

//+------------------------------------------------------------------+
//| Check if we have an open position                                  |
//+------------------------------------------------------------------+
bool HasOpenPosition()
{
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetString(POSITION_SYMBOL) == _Symbol)
            {
                ulong magic = PositionGetInteger(POSITION_MAGIC);
                if(magic == MagicNumber)
                    return true;
            }
        }
    }
    return false;
}
```

---

## Best Practices

### 1. Always Check Trading Permissions

```mql5
bool CanTrade()
{
    if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED)) return false;
    if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT)) return false;
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) return false;
    return true;
}
```

### 2. Validate Trade Requests

Always use `OrderCheck()` before `OrderSend()`:

```mql5
MqlTradeRequest request = {};
MqlTradeCheckResult check = {};

// Prepare request...

if(OrderCheck(request, check))
{
    // Request is valid, proceed
    OrderSend(request, result);
}
else
{
    Print("Request invalid: ", check.comment);
}
```

### 3. Handle Errors Properly

```mql5
if(!trade.Buy(volume, symbol, price, sl, tp))
{
    uint retcode = trade.ResultRetcode();
    Print("Trade failed: ", trade.ResultRetcodeDescription());

    switch(retcode)
    {
        case 10019: // Insufficient funds
            Print("Not enough money to open position");
            break;
        case 10006: // Request rejected
            Print("Request rejected by server");
            break;
        case 10004: // Requote
            // Consider retrying with new price
            break;
    }
}
```

### 4. Use Proper Money Management

```mql5
double CalculateLotSize(double riskPercent)
{
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double riskAmount = balance * riskPercent / 100.0;

    double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
    double stopLossPoints = StopLossPoints; // Your SL in points

    if(stopLossPoints == 0 || tickValue == 0)
        return 0.01; // Minimum lot

    double lotSize = riskAmount / (stopLossPoints * tickValue);

    // Normalize to symbol's lot step
    double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    lotSize = MathFloor(lotSize / lotStep) * lotStep;

    // Check min/max lots
    double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);

    lotSize = MathMax(lotSize, minLot);
    lotSize = MathMin(lotSize, maxLot);

    return lotSize;
}
```

### 5. Implement Trailing Stop

```mql5
void CheckTrailingStop()
{
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetString(POSITION_SYMBOL) == _Symbol)
            {
                ulong ticket = PositionGetInteger(POSITION_TICKET);
                double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
                double currentSL = PositionGetDouble(POSITION_SL);
                double currentTP = PositionGetDouble(POSITION_TP);
                ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

                double newSL = 0;
                double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
                double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
                int trailPoints = 200; // Trailing stop distance

                if(type == POSITION_TYPE_BUY)
                {
                    newSL = bid - trailPoints * _Point;
                    if(newSL > currentSL + 10 * _Point)
                    {
                        trade.PositionModify(ticket, newSL, currentTP);
                    }
                }
                else if(type == POSITION_TYPE_SELL)
                {
                    newSL = ask + trailPoints * _Point;
                    if(newSL < currentSL - 10 * _Point || currentSL == 0)
                    {
                        trade.PositionModify(ticket, newSL, currentTP);
                    }
                }
            }
        }
    }
}
```

### 6. Use Asynchronous Trading for Multiple Orders

When opening/closing multiple positions at once:

```mql5
void CloseAllPositions()
{
    trade.SetAsyncMode(true);

    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetString(POSITION_SYMBOL) == _Symbol)
            {
                ulong ticket = PositionGetInteger(POSITION_TICKET);
                trade.PositionClose(ticket);
            }
        }
    }

    // Results will be processed in OnTradeTransaction()
}
```

### 7. Log Trade Operations

```mql5
void LogTradeOperation(const MqlTradeResult& result)
{
    string logMessage = StringFormat(
        "Trade: retcode=%d, deal=%I64u, order=%I64u, volume=%.2f, price=%.5f, comment=%s",
        result.retcode,
        result.deal,
        result.order,
        result.volume,
        result.price,
        result.comment
    );

    // Log to file
    int handle = FileOpen("trades.log", FILE_WRITE|FILE_READ|FILE_TXT|FILE_ANSI, '\n');
    if(handle != INVALID_HANDLE)
    {
        FileSeek(handle, 0, SEEK_END);
        FileWriteString(handle, TimeToString(TimeCurrent()) + ": " + logMessage + "\n");
        FileClose(handle);
    }

    Print(logMessage);
}
```

---

## Error Handling Reference

### Common Return Codes

| Code | Name | Handling |
|------|------|----------|
| 0 | TRADE_RETCODE_DONE | Success - no action needed |
| 10004 | TRADE_RETCODE_REQUOTE | Requote - retry with current prices |
| 10006 | TRADE_RETCODE_REJECT | Request rejected - check parameters |
| 10019 | TRADE_RETCODE_NO_MONEY | Insufficient funds - reduce volume or wait |
| 10026 | TRADE_RETCODE_AUTO_TRADE_DISABLED | Auto trading disabled - enable in terminal |
| 10027 | TRADE_RETCODE_AUTO_TRADE_DISABLED_BY_CLIENT | EA trading disabled - enable EA trading |

### Return Code Check Function

```mql5
bool IsTradeError(uint retcode)
{
    return (retcode != 0 && retcode != 10009 && retcode != 10008);
}

string GetRetcodeDescription(uint retcode)
{
    switch(retcode)
    {
        case 0: return "No error";
        case 10004: return "Requote";
        case 10006: return "Request rejected";
        case 10007: return "Request canceled by trader";
        case 10010: return "Only partial execution";
        case 10011: return "Trade error";
        case 10012: return "Request timeout";
        case 10013: return "Invalid request";
        case 10014: return "Invalid volume";
        case 10015: return "Invalid price";
        case 10016: return "Invalid stops";
        case 10017: return "Trade disabled";
        case 10018: return "Market closed";
        case 10019: return "Insufficient funds";
        case 10020: return "Prices changed";
        case 10021: return "No quotes";
        case 10022: return "Invalid expiration";
        case 10023: return "Order state changed";
        case 10024: return "Too many requests";
        case 10025: return "No changes";
        case 10026: return "Autotrading disabled";
        case 10027: return "Autotrading disabled by client";
        case 10028: return "Request blocked";
        case 10029: return "Connection lost";
        case 10030: return "Only for real accounts";
        case 10031: return "Position limit reached";
        case 10032: return "Pending order limit";
        case 10033: return "Volume limit";
        case 10034: return "Position prohibited";
        case 10035: return "Close by opposite prohibited";
        case 10036: return "Close by symbol prohibited";
        default: return "Unknown error";
    }
}
```

---

## See Also

- [Account Information](./account_information.md)
- [Trading Constants](./trading_constants.md)
- [Order Functions](./order_functions.md)
- [Position Functions](./position_functions.md)
