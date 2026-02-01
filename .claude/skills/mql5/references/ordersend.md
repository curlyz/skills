---
title: OrderSend Function
source: https://www.mql5.com/en/docs/trading/ordersend
category: trading
fetched: 2025-02-01
---

# OrderSend Function

**Source:** [https://www.mql5.com/en/docs/trading/ordersend](https://www.mql5.com/en/docs/trading/ordersend)

## Table of Contents

- [Overview](#overview)
- [Syntax](#syntax)
- [Parameters](#parameters)
- [Return Value](#return-value)
- [Common Trade Actions](#common-trade-actions)
- [Code Examples](#code-examples)
- [Error Handling](#error-handling)
- [Best Practices](#best-practices)
- [See Also](#see-also)

## Overview

The `OrderSend()` function is used for executing trade operations by sending requests to a trade server. It is the primary function for placing orders, opening positions, modifying orders, and closing positions.

**Key Points:**

- Sends trade requests to the server synchronously
- Returns `true` if the request structure is valid (not necessarily if trade succeeded)
- Must check the `result.retcode` field to determine actual success
- Always check with `OrderCheck()` before sending to validate funds

## Syntax

```mql5
bool OrderSend(
    MqlTradeRequest& request,  // Trade request structure
    MqlTradeResult& result     // Trade result structure
);
```

## Parameters

### request (MqlTradeRequest)

A structure describing the trade activity. Contains fields such as:

- `action` - Trade action type (see [Trade Actions](trade_actions.md))
- `symbol` - Symbol name for trading
- `volume` - Volume in lots
- `type` - Order type (BUY, SELL, BUY_LIMIT, etc.)
- `price` - Price for execution or placement
- `sl` - Stop Loss level
- `tp` - Take Profit level
- `magic` - Expert Advisor ID number
- `comment` - Order comment
- `position` - Position ticket (for modifications/closing)
- `order` - Order ticket (for modifications/cancellation)

### result (MqlTradeResult)

A structure that receives the result of the trade operation:

- `retcode` - Return code of the trade server
- `deal` - Deal ticket if executed
- `order` - Order ticket if placed
- `volume` - Executed volume
- `price` - Execution price
- `bid` - Current bid price
- `ask` - Current ask price
- `comment` - Comment to the reply code
- `request_id` - Request ID for async operations

## Return Value

Returns `true` if the request structure passed basic validation and was sent to the server. Returns `false` if there were critical errors in the request structure.

**Important:** `true` return value does NOT mean the trade was successful. Always check `result.retcode` for the actual result.

## Common Trade Actions

### 1. Market Order (Open Position)

```mql5
// Prepare trade request and result structures
MqlTradeRequest request = {};
MqlTradeResult result = {};

// Set up a basic market buy order
request.action = TRADE_ACTION_DEAL;           // Immediate execution
request.symbol = _Symbol;                     // Current symbol
request.volume = 0.1;                         // 0.1 lots
request.type = ORDER_TYPE_BUY;                // Buy order
request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);  // Current ask price
request.deviation = 10;                       // Max price deviation (points)
request.magic = 123456;                       // EA magic number
request.comment = "Open buy position";

// Send the order
if(OrderSend(request, result)) {
    // Check if order was executed successfully
    if(result.retcode == TRADE_RETCODE_DONE) {
        Print("Position opened successfully. Ticket: ", result.order);
    } else {
        Print("Order failed with code: ", result.retcode);
        Print("Comment: ", result.comment);
    }
} else {
    Print("OrderSend failed: ", result.comment);
}
```

### 2. Pending Order (Place Limit Order)

```mql5
MqlTradeRequest request = {};
MqlTradeResult result = {};

request.action = TRADE_ACTION_PENDING;         // Place pending order
request.symbol = _Symbol;
request.volume = 0.1;
request.type = ORDER_TYPE_BUY_LIMIT;           // Buy limit order

// Calculate price 200 points below current ask
double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
request.price = NormalizeDouble(ask - 200 * _Point, _Digits);

// Set stop loss and take profit
request.sl = NormalizeDouble(request.price - 500 * _Point, _Digits);
request.tp = NormalizeDouble(request.price + 1000 * _Point, _Digits);

request.magic = 123456;
request.comment = "Buy limit order";

if(OrderSend(request, result)) {
    if(result.retcode == TRADE_RETCODE_PLACED) {
        Print("Pending order placed. Ticket: ", result.order);
    }
} else {
    Print("Failed to place pending order: ", result.comment);
}
```

### 3. Modify Position (Set Stop Loss/Take Profit)

```mql5
MqlTradeRequest request = {};
MqlTradeResult result = {};

ulong positionTicket = 123456;

// Select position to modify
if(PositionSelectByTicket(positionTicket)) {
    request.action = TRADE_ACTION_SLTP;            // Modify SL/TP
    request.position = positionTicket;
    request.symbol = _Symbol;

    // Calculate new stop loss and take profit
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    request.sl = NormalizeDouble(openPrice - 500 * _Point, _Digits);
    request.tp = NormalizeDouble(openPrice + 1000 * _Point, _Digits);

    if(OrderSend(request, result)) {
        if(result.retcode == TRADE_RETCODE_DONE) {
            Print("Position modified successfully");
        }
    } else {
        Print("Failed to modify position: ", result.comment);
    }
}
```

### 4. Close Position

```mql5
MqlTradeRequest request = {};
MqlTradeResult result = {};

ulong positionTicket = 123456;

// Select position to get its properties
if(PositionSelectByTicket(positionTicket)) {
    request.action = TRADE_ACTION_DEAL;
    request.position = positionTicket;
    request.symbol = PositionGetString(POSITION_SYMBOL);
    request.volume = PositionGetDouble(POSITION_VOLUME);

    // Determine opposite order type for closing
    ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    request.type = (posType == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;

    // Set appropriate closing price
    if(request.type == ORDER_TYPE_SELL) {
        request.price = SymbolInfoDouble(request.symbol, SYMBOL_BID);
    } else {
        request.price = SymbolInfoDouble(request.symbol, SYMBOL_ASK);
    }

    request.deviation = 10;
    request.magic = 123456;
    request.comment = "Close position";

    if(OrderSend(request, result)) {
        if(result.retcode == TRADE_RETCODE_DONE) {
            Print("Position closed successfully");
        }
    } else {
        Print("Failed to close position: ", result.comment);
    }
}
```

### 5. Cancel Pending Order

```mql5
MqlTradeRequest request = {};
MqlTradeResult result = {};

ulong orderTicket = 789012;

request.action = TRADE_ACTION_REMOVE;          // Remove pending order
request.order = orderTicket;                   // Order ticket to cancel

if(OrderSend(request, result)) {
    if(result.retcode == TRADE_RETCODE_DONE) {
        Print("Pending order cancelled successfully");
    }
} else {
    Print("Failed to cancel order: ", result.comment);
}
```

## Code Examples

### Complete Buy Order with Validation

```mql5
// Input parameters
input double LotSize = 0.1;
input int StopLossPoints = 500;
input int TakeProfitPoints = 1000;
input long MagicNumber = 123456;

//+------------------------------------------------------------------+
//| Open a buy position with proper validation                       |
//+------------------------------------------------------------------+
void OpenBuyPosition() {
    MqlTradeRequest request = {};
    MqlTradeResult result = {};
    MqlTradeCheckResult checkResult = {};

    // Prepare the request
    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = LotSize;
    request.type = ORDER_TYPE_BUY;
    request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    request.deviation = 10;
    request.magic = MagicNumber;
    request.comment = "Buy position";

    // Calculate stop loss and take profit
    double ask = request.price;
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

    request.sl = NormalizeDouble(ask - StopLossPoints * point, digits);
    request.tp = NormalizeDouble(ask + TakeProfitPoints * point, digits);

    // Step 1: Check if trading is allowed
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) {
        Print("Trading is disabled in terminal");
        return;
    }

    // Step 2: Check the order before sending
    if(!OrderCheck(request, checkResult)) {
        Print("Order check failed:");
        Print("  Retcode: ", checkResult.retcode);
        Print("  Comment: ", checkResult.comment);
        return;
    }

    // Step 3: Send the order
    ResetLastError();
    if(!OrderSend(request, result)) {
        Print("OrderSend failed:");
        Print("  Error code: ", GetLastError());
        Print("  Retcode: ", result.retcode);
        Print("  Comment: ", result.comment);
        return;
    }

    // Step 4: Check the result
    if(result.retcode == TRADE_RETCODE_DONE) {
        Print("Position opened successfully!");
        Print("  Order ticket: ", result.order);
        Print("  Deal ticket: ", result.deal);
        Print("  Volume: ", result.volume);
        Print("  Price: ", result.price);
    } else if(result.retcode == TRADE_RETCODE_PLACED) {
        Print("Order placed successfully!");
        Print("  Order ticket: ", result.order);
    } else {
        Print("Order returned unexpected result:");
        Print("  Retcode: ", result.retcode);
        Print("  Comment: ", result.comment);
    }
}
```

### Simple Market Order Function

```mql5
//+------------------------------------------------------------------+
//| Open a market order                                              |
//+------------------------------------------------------------------+
ulong OpenMarketOrder(ENUM_ORDER_TYPE orderType, double volume) {
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    // Prepare request
    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = volume;
    request.type = orderType;
    request.deviation = 10;
    request.magic = 123456;
    request.comment = "Market order";

    // Set price based on order type
    if(orderType == ORDER_TYPE_BUY) {
        request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    } else if(orderType == ORDER_TYPE_SELL) {
        request.price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    } else {
        Print("Invalid order type for market order");
        return 0;
    }

    // Send order
    if(OrderSend(request, result)) {
        if(result.retcode == TRADE_RETCODE_DONE) {
            Print("Order executed. Ticket: ", result.order);
            return result.order;
        } else {
            Print("Order failed. Retcode: ", result.retcode, " Comment: ", result.comment);
        }
    } else {
        Print("OrderSend failed. Comment: ", result.comment);
    }

    return 0;
}

// Usage example:
void OnStart() {
    ulong ticket = OpenMarketOrder(ORDER_TYPE_BUY, 0.1);
    if(ticket > 0) {
        Print("Position opened with ticket: ", ticket);
    }
}
```

## Error Handling

### Common Return Codes

| Return Code | Value | Description |
|-------------|-------|-------------|
| `TRADE_RETCODE_DONE` | 0 | Request completed successfully |
| `TRADE_RETCODE_PLACED` | 10009 | Order placed |
| `TRADE_RETCODE_NO_MONEY` | 10004 | Not enough money |
| `TRADE_RETCODE_MARKET_CLOSED` | 10006 | Market is closed |
| `TRADE_RETCODE_REQUOTE` | 10004 | Requote received |
| `TRADE_RETCODE_INVALID_VOLUME` | 10013 | Invalid volume |
| `TRADE_RETCODE_INVALID_PRICE` | 10015 | Invalid price |
| `TRADE_RETCODE_INVALID_STOPS` | 10016 | Invalid stops |
| `TRADE_RETCODE_POSITION_CLOSED` | 10011 | Position already closed |

### Error Handling Example

```mql5
//+------------------------------------------------------------------+
//| Handle order errors                                              |
//+------------------------------------------------------------------+
void HandleOrderError(uint retcode) {
    switch(retcode) {
        case TRADE_RETCODE_DONE:
            Print("Success: Order executed");
            break;
        case TRADE_RETCODE_PLACED:
            Print("Success: Order placed");
            break;
        case TRADE_RETCODE_NO_MONEY:
            Print("Error: Not enough money to execute order");
            break;
        case TRADE_RETCODE_MARKET_CLOSED:
            Print("Error: Market is closed");
            break;
        case TRADE_RETCODE_REQUOTE:
            Print("Error: Requote - price changed");
            break;
        case TRADE_RETCODE_INVALID_VOLUME:
            Print("Error: Invalid volume - check min/max volume");
            break;
        case TRADE_RETCODE_INVALID_PRICE:
            Print("Error: Invalid price - normalize properly");
            break;
        case TRADE_RETCODE_INVALID_STOPS:
            Print("Error: Invalid stops - check minimum distance");
            break;
        default:
            Print("Error: Unknown return code: ", retcode);
            break;
    }
}
```

## Best Practices

### 1. Always Validate Before Sending

```mql5
MqlTradeCheckResult checkResult;
if(!OrderCheck(request, checkResult)) {
    Print("Insufficient funds or invalid parameters");
    Print("Balance: ", checkResult.balance);
    Print("Equity: ", checkResult.equity);
    Print("Margin: ", checkResult.margin);
    return;
}
```

### 2. Normalize Prices Properly

```mql5
// Get symbol digits
int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

// Normalize all price values
double price = NormalizeDouble(ask, digits);
double sl = NormalizeDouble(ask - 500 * _Point, digits);
double tp = NormalizeDouble(ask + 1000 * _Point, digits);

request.price = price;
request.sl = sl;
request.tp = tp;
```

### 3. Check Minimum Stop Level

```mql5
// Get minimum stop level
int stopLevel = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);

// Ensure stops are at minimum distance
double openPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
double minSL = openPrice - stopLevel * _Point;
double minTP = openPrice + stopLevel * _Point;

// Adjust if necessary
if(request.sl > minSL) {
    Print("Stop loss too close to current price");
}
```

### 4. Use Magic Numbers

```mql5
// Define unique magic number for your EA
input long EA_MAGIC = 123456;

// Always set magic number
request.magic = EA_MAGIC;

// This allows filtering positions by EA
```

### 5. Log All Trading Activity

```mql5
if(OrderSend(request, result)) {
    Print("Order sent successfully");
    Print("  Action: ", request.action);
    Print("  Type: ", request.type);
    Print("  Volume: ", request.volume);
    Print("  Price: ", request.price);
    Print("  Result: ", result.retcode);
    Print("  Order: ", result.order);
    Print("  Deal: ", result.deal);
}
```

## See Also

- [OrderCheck](ordercheck.md) - Validate orders before sending
- [OrderCalcMargin](ordercalcmargin.md) - Calculate required margin
- [Trading Functions](trading_functions.md) - Overview of trading functions
- [Trade Actions](trade_actions.md) - Detailed trade action types
- [Market Information](market_info.md) - Symbol properties and pricing

**Official Documentation:** [MQL5 OrderSend](https://www.mql5.com/en/docs/trading/ordersend)
