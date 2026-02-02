# Trade Actions - MQL5 Reference

Complete reference for trade action enumerations in MQL5, including detailed descriptions, usage examples, and practical implementation patterns.

## Table of Contents

- [Overview](#overview)
- [ENUM_TRADE_REQUEST_ACTIONS](#enum_trade_request_actions)
- [Detailed Action Descriptions](#detailed-action-descriptions)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [Error Handling](#error-handling)
- [Related Constants](#related-constants)

---

## Overview

Trade actions define the type of operation to perform when sending trade requests in MQL5. They are specified in the `MqlTradeRequest.action` field and determine how the trade server will process the request.

### Purpose

Trade actions control:
- **Opening positions** (market orders)
- **Placing pending orders** (limit, stop, stop-limit)
- **Modifying orders** (price, volume, expiration)
- **Modifying positions** (Stop Loss, Take Profit)
- **Deleting orders** (canceling pending orders)
- **Closing positions** (by opposite position)

### Related Files

- [Trading Constants](./trading_constants.md) - Complete trading reference
- [Trade Functions](./trading_functions.md) - Order execution functions
- [Order Functions](./order_functions.md) - Order management

---

## ENUM_TRADE_REQUEST_ACTIONS

The `ENUM_TRADE_REQUEST_ACTIONS` enumeration defines all possible trade operations in MQL5.

### Enumeration Values

| Constant | Value | Description |
|----------|-------|-------------|
| `TRADE_ACTION_DEAL` | 1 | Place a market order for immediate execution |
| `TRADE_ACTION_PENDING` | 2 | Place a pending order for execution under specified conditions |
| `TRADE_ACTION_SLTP` | 3 | Modify Stop Loss and Take Profit values of an open position |
| `TRADE_ACTION_MODIFY` | 4 | Modify parameters of a pending order (price, volume, expiration) |
| `TRADE_ACTION_REMOVE` | 5 | Delete a pending order placed previously |
| `TRADE_ACTION_CLOSE_BY` | 6 | Close a position by an opposite position (hedging mode only) |

### Basic Usage

```mql5
#include <Trade/Trade.mqh>

MqlTradeRequest request = {};
MqlTradeResult result = {};

// Zero initialize
ZeroMemory(request);
ZeroMemory(result);

// Set action type
request.action = TRADE_ACTION_DEAL;

// Send request
if(!OrderSend(request, result))
{
    Print("OrderSend error: ", GetLastError());
}
```

---

## Detailed Action Descriptions

### TRADE_ACTION_DEAL

**Value**: 1

**Description**: Place a market order for immediate execution at current market prices.

**Use Cases**:
- Opening buy positions
- Opening sell positions
- Closing positions partially or fully
- Immediate market entries and exits

**Required Fields**:
```mql5
request.action = TRADE_ACTION_DEAL;
request.symbol = _Symbol;           // Required: Symbol to trade
request.volume = 0.1;               // Required: Volume in lots
request.type = ORDER_TYPE_BUY;      // Required: Order type (BUY/SELL)
request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);  // Required: Price
request.comment = "Market order";   // Optional: Comment
request.magic = 123456;             // Optional: Magic number
request.deviation = 10;             // Optional: Max price deviation
```

**Example - Open Buy Position**:
```mql5
#define EXPERT_MAGIC 123456

void OpenBuyPosition(double volume)
{
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = volume;
    request.type = ORDER_TYPE_BUY;
    request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    request.deviation = 5;
    request.magic = EXPERT_MAGIC;
    request.comment = "Buy position";

    if(OrderSend(request, result))
    {
        Print("Buy order placed successfully. Ticket: ", result.order);
    }
    else
    {
        Print("OrderSend error ", GetLastError());
    }
}
```

**Example - Close Position Partially**:
```mql5
void ClosePositionPartial(ulong ticket, double volume)
{
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;
    request.position = ticket;
    request.symbol = _Symbol;
    request.volume = volume;

    // Determine direction based on position type
    if(PositionSelectByTicket(ticket))
    {
        ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        request.type = (type == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
        request.price = (type == POSITION_TYPE_BAY) ?
            SymbolInfoDouble(_Symbol, SYMBOL_BID) :
            SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    }

    if(OrderSend(request, result))
    {
        Print("Position closed partially. Ticket: ", ticket, " Volume: ", volume);
    }
}
```

---

### TRADE_ACTION_PENDING

**Value**: 2

**Description**: Place a pending order that will be executed when specified conditions are met.

**Use Cases**:
- Limit orders (buy/sell at better prices)
- Stop orders (enter on breakout)
- Stop-Limit orders (two-stage entry)
- Conditional order placement

**Required Fields**:
```mql5
request.action = TRADE_ACTION_PENDING;
request.symbol = _Symbol;           // Required: Symbol
request.volume = 0.1;               // Required: Volume
request.type = ORDER_TYPE_BUY_LIMIT; // Required: Order type
request.price = 1.0800;             // Required: Execution price
```

**Optional Fields**:
```mql5
request.stoplimit = 1.0790;         // For Stop-Limit orders
request.type_filling = ORDER_FILLING_RETURN;  // Filling type
request.type_time = ORDER_TIME_GTC; // Expiration type
request.expiration = TimeCurrent() + 86400;  // Expiration time
request.sl = 1.0750;                // Stop Loss
request.tp = 1.0900;                // Take Profit
```

**Example - Buy Limit Order**:
```mql5
void PlaceBuyLimit(double volume, double price)
{
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_PENDING;
    request.symbol = _Symbol;
    request.volume = volume;
    request.type = ORDER_TYPE_BUY_LIMIT;
    request.price = price;
    request.type_filling = ORDER_FILLING_RETURN;
    request.type_time = ORDER_TIME_GTC;
    request.magic = 123456;
    request.comment = "Buy Limit";

    if(OrderSend(request, result))
    {
        Print("Buy Limit placed. Ticket: ", result.order);
    }
}
```

**Example - Buy Stop-Limit Order**:
```mql5
void PlaceBuyStopLimit(double volume, double stopPrice, double limitPrice)
{
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_PENDING;
    request.symbol = _Symbol;
    request.volume = volume;
    request.type = ORDER_TYPE_BUY_STOP_LIMIT;
    request.price = stopPrice;        // Activation price
    request.stoplimit = limitPrice;   // Limit order price
    request.type_time = ORDER_TIME_GTC;
    request.magic = 123456;

    if(OrderSend(request, result))
    {
        Print("Buy Stop-Limit placed. Ticket: ", result.order);
    }
}
```

**Visual Representation**:
```
Stop-Limit Order Flow:

Price
  ↑
  │  Stop Price (activation)
  │  ┌─────────────┐
  │  │ Stop Limit  │  Activates when price hits stop level
  │  │   Order     │
  │  └─────────────┘
  │       ↓
  │  ┌─────────────┐
  │  │   Limit     │  Places Limit order at stoplimit price
  │  │   Order     │
  │  └─────────────┘
  │
  └─────────────────────────→ Time
```

---

### TRADE_ACTION_SLTP

**Value**: 3

**Description**: Modify Stop Loss and Take Profit values of an open position without changing other parameters.

**Use Cases**:
- Trailing stop implementations
- Risk management adjustments
- Profit taking strategies
- Breakeven implementations

**Required Fields**:
```mql5
request.action = TRADE_ACTION_SLTP;
request.position = ticket;           // Required: Position ticket
request.symbol = _Symbol;            // Required: Symbol
```

**Optional Fields**:
```mql5
request.sl = newStopLoss;            // New Stop Loss (0 to remove)
request.tp = newTakeProfit;          // New Take Profit (0 to remove)
```

**Example - Set Breakeven**:
```mql5
void SetBreakeven(ulong ticket, int points)
{
    if(!PositionSelectByTicket(ticket))
        return;

    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_SLTP;
    request.position = ticket;
    request.symbol = _Symbol;

    // Set breakeven with buffer
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    double buffer = points * point;

    if(type == POSITION_TYPE_BUY)
    {
        if(currentPrice > openPrice + buffer)
        {
            request.sl = NormalizeDouble(openPrice + buffer, _Digits);
        }
    }
    else if(type == POSITION_TYPE_SELL)
    {
        if(currentPrice < openPrice - buffer)
        {
            request.sl = NormalizeDouble(openPrice - buffer, _Digits);
        }
    }

    if(request.sl != 0)
    {
        if(OrderSend(request, result))
        {
            Print("Breakeven set for position ", ticket);
        }
    }
}
```

**Example - Trailing Stop**:
```mql5
void TrailingStop(ulong ticket, int trailPoints)
{
    if(!PositionSelectByTicket(ticket))
        return;

    double sl = PositionGetDouble(POSITION_SL);
    double tp = PositionGetDouble(POSITION_TP);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_SLTP;
    request.position = ticket;
    request.symbol = _Symbol;
    request.tp = tp;  // Keep existing TP

    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    double trailDistance = trailPoints * point;

    if(type == POSITION_TYPE_BUY)
    {
        double newSL = currentPrice - trailDistance;
        if(newSL > sl + trailDistance * 0.5)  // Only move if favorable
        {
            request.sl = NormalizeDouble(newSL, _Digits);
        }
    }
    else if(type == POSITION_TYPE_SELL)
    {
        double newSL = currentPrice + trailDistance;
        if(newSL < sl - trailDistance * 0.5 || sl == 0)
        {
            request.sl = NormalizeDouble(newSL, _Digits);
        }
    }

    if(request.sl != sl)
    {
        if(OrderSend(request, result))
        {
            Print("Trailing stop updated for position ", ticket);
        }
    }
}
```

---

### TRADE_ACTION_MODIFY

**Value**: 4

**Description**: Modify parameters of a previously placed pending order.

**Use Cases**:
- Adjusting pending order prices
- Changing order volume
- Updating Stop Loss/Take Profit
- Modifying expiration time

**Required Fields**:
```mql5
request.action = TRADE_ACTION_MODIFY;
request.order = orderTicket;           // Required: Order ticket
request.symbol = _Symbol;              // Required: Symbol
request.price = newPrice;              // Required: New price
```

**Optional Fields**:
```mql5
request.sl = newStopLoss;              // New Stop Loss
request.tp = newTakeProfit;            // New Take Profit
request.volume = newVolume;            // New volume
request.type_time = ORDER_TIME_SPECIFIED;  // New expiration type
request.expiration = newExpiration;    // New expiration time
```

**Example - Modify Pending Order Price**:
```mql5
void ModifyOrderPrice(ulong ticket, double newPrice)
{
    if(OrderSelect(ticket))
    {
        MqlTradeRequest request = {};
        MqlTradeResult result = {};

        request.action = TRADE_ACTION_MODIFY;
        request.order = ticket;
        request.symbol = OrderGetString(ORDER_SYMBOL);
        request.price = NormalizeDouble(newPrice, _Digits);

        // Preserve existing SL/TP
        request.sl = OrderGetDouble(ORDER_SL);
        request.tp = OrderGetDouble(ORDER_TP);
        request.volume = OrderGetDouble(ORDER_VOLUME_CURRENT);
        request.type_time = (ENUM_ORDER_TYPE_TIME)OrderGetInteger(ORDER_TYPE_TIME);
        request.expiration = (datetime)OrderGetInteger(ORDER_EXPIRATION);

        if(OrderSend(request, result))
        {
            Print("Order modified successfully. Ticket: ", ticket);
        }
    }
}
```

**Example - Adjust Order Volume**:
```mql5
bool ModifyOrderVolume(ulong ticket, double newVolume)
{
    if(!OrderSelect(ticket))
        return false;

    // Validate volume
    double minLot = SymbolInfoDouble(OrderGetString(ORDER_SYMBOL), SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(OrderGetString(ORDER_SYMBOL), SYMBOL_VOLUME_MAX);

    if(newVolume < minLot || newVolume > maxLot)
    {
        Print("Invalid volume: ", newVolume);
        return false;
    }

    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_MODIFY;
    request.order = ticket;
    request.symbol = OrderGetString(ORDER_SYMBOL);
    request.volume = newVolume;

    // Preserve other parameters
    request.price = OrderGetDouble(ORDER_PRICE_OPEN);
    request.sl = OrderGetDouble(ORDER_SL);
    request.tp = OrderGetDouble(ORDER_TP);

    if(OrderSend(request, result))
    {
        Print("Order volume modified. Ticket: ", ticket, " New volume: ", newVolume);
        return true;
    }

    return false;
}
```

---

### TRADE_ACTION_REMOVE

**Value**: 5

**Description**: Delete a pending order that was placed previously.

**Use Cases**:
- Canceling unexecuted limit orders
- Canceling unexecuted stop orders
- Removing expired orders
- Cleanup operations

**Required Fields**:
```mql5
request.action = TRADE_ACTION_REMOVE;
request.order = orderTicket;           // Required: Order ticket
```

**Example - Delete Pending Order**:
```mql5
bool DeletePendingOrder(ulong ticket)
{
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_REMOVE;
    request.order = ticket;

    if(OrderSend(request, result))
    {
        Print("Pending order deleted. Ticket: ", ticket);
        return true;
    }
    else
    {
        Print("Failed to delete order ", ticket, " Error: ", GetLastError());
        return false;
    }
}
```

**Example - Delete All Pending Orders for Symbol**:
```mql5
void DeleteAllPendingOrders(string symbol)
{
    int total = OrdersTotal();
    int deleted = 0;

    for(int i = total - 1; i >= 0; i--)
    {
        ulong ticket = OrderGetTicket(i);
        if(OrderGetString(ORDER_SYMBOL) == symbol)
        {
            MqlTradeRequest request = {};
            MqlTradeResult result = {};

            request.action = TRADE_ACTION_REMOVE;
            request.order = ticket;

            if(OrderSend(request, result))
            {
                deleted++;
            }
        }
    }

    Print("Deleted ", deleted, " pending orders for ", symbol);
}
```

---

### TRADE_ACTION_CLOSE_BY

**Value**: 6

**Description**: Close a position by an opposite position (available only in hedging mode).

**Use Cases**:
- Netting opposite positions
- Reducing margin requirements
- Hedging strategy cleanup

**Required Fields**:
```mql5
request.action = TRADE_ACTION_CLOSE_BY;
request.position = positionTicket;      // Required: Position to close
request.position_by = oppositeTicket;   // Required: Opposite position ticket
```

**Important Notes**:
- Only available in **hedging mode**
- Both positions must have the same symbol
- Positions must be in opposite directions (one buy, one sell)
- The smaller position is closed completely
- If volumes differ, the larger position remains with the difference

**Example - Close By Opposite**:
```mql5
bool CloseByOpposite(ulong positionTicket)
{
    if(!PositionSelectByTicket(positionTicket))
        return false;

    string symbol = PositionGetString(POSITION_SYMBOL);
    ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    double volume = PositionGetDouble(POSITION_VOLUME);

    // Find opposite position
    int total = PositionsTotal();
    for(int i = 0; i < total; i++)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            if(PositionGetString(POSITION_SYMBOL) == symbol)
            {
                ENUM_POSITION_TYPE oppositeType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

                // Check if opposite type
                if((type == POSITION_TYPE_BUY && oppositeType == POSITION_TYPE_SELL) ||
                   (type == POSITION_TYPE_SELL && oppositeType == POSITION_TYPE_BUY))
                {
                    ulong oppositeTicket = PositionGetInteger(POSITION_TICKET);

                    MqlTradeRequest request = {};
                    MqlTradeResult result = {};

                    request.action = TRADE_ACTION_CLOSE_BY;
                    request.position = positionTicket;
                    request.position_by = oppositeTicket;

                    if(OrderSend(request, result))
                    {
                        Print("Position ", positionTicket, " closed by ", oppositeTicket);
                        return true;
                    }
                }
            }
        }
    }

    return false;
}
```

**Example - Close All Opposite Positions**:
```mql5
void CloseAllOppositePositions(string symbol)
{
    int total = PositionsTotal();
    int closed = 0;

    for(int i = total - 1; i >= 0; i--)
    {
        ulong ticket1 = PositionGetTicket(i);
        if(ticket1 == 0)
            continue;

        if(!PositionSelectByTicket(ticket1))
            continue;

        if(PositionGetString(POSITION_SYMBOL) != symbol)
            continue;

        ENUM_POSITION_TYPE type1 = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

        // Search for opposite position
        for(int j = i - 1; j >= 0; j--)
        {
            ulong ticket2 = PositionGetTicket(j);
            if(ticket2 == 0)
                continue;

            if(!PositionSelectByTicket(ticket2))
                continue;

            if(PositionGetString(POSITION_SYMBOL) != symbol)
                continue;

            ENUM_POSITION_TYPE type2 = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

            // Check if opposite
            if(type1 != type2)
            {
                MqlTradeRequest request = {};
                MqlTradeResult result = {};

                request.action = TRADE_ACTION_CLOSE_BY;
                request.position = ticket1;
                request.position_by = ticket2;

                if(OrderSend(request, result))
                {
                    closed++;
                    break;  // Move to next position
                }
            }
        }
    }

    Print("Closed ", closed, " opposite position pairs for ", symbol);
}
```

---

## Practical Examples

### Complete Trading Function Library

```mql5
#include <Trade/Trade.mqh>

class CTradeActions
{
protected:
    MqlTradeRequest m_request;
    MqlTradeResult m_result;
    ulong m_magic;

public:
    CTradeActions(ulong magic = 0)
    {
        m_magic = magic;
        ZeroMemory(m_request);
        ZeroMemory(m_result);
    }

    // Open market buy position
    bool Buy(double volume, string symbol = NULL)
    {
        if(symbol == NULL)
            symbol = _Symbol;

        ZeroMemory(m_request);
        ZeroMemory(m_result);

        m_request.action = TRADE_ACTION_DEAL;
        m_request.symbol = symbol;
        m_request.volume = volume;
        m_request.type = ORDER_TYPE_BUY;
        m_request.price = SymbolInfoDouble(symbol, SYMBOL_ASK);
        m_request.deviation = 10;
        m_request.magic = m_magic;
        m_request.comment = "Buy";

        return OrderSend(m_request, m_result);
    }

    // Open market sell position
    bool Sell(double volume, string symbol = NULL)
    {
        if(symbol == NULL)
            symbol = _Symbol;

        ZeroMemory(m_request);
        ZeroMemory(m_result);

        m_request.action = TRADE_ACTION_DEAL;
        m_request.symbol = symbol;
        m_request.volume = volume;
        m_request.type = ORDER_TYPE_SELL;
        m_request.price = SymbolInfoDouble(symbol, SYMBOL_BID);
        m_request.deviation = 10;
        m_request.magic = m_magic;
        m_request.comment = "Sell";

        return OrderSend(m_request, m_result);
    }

    // Place Buy Limit order
    bool BuyLimit(double volume, double price, string symbol = NULL)
    {
        if(symbol == NULL)
            symbol = _Symbol;

        ZeroMemory(m_request);
        ZeroMemory(m_result);

        m_request.action = TRADE_ACTION_PENDING;
        m_request.symbol = symbol;
        m_request.volume = volume;
        m_request.type = ORDER_TYPE_BUY_LIMIT;
        m_request.price = price;
        m_request.type_time = ORDER_TIME_GTC;
        m_request.magic = m_magic;
        m_request.comment = "Buy Limit";

        return OrderSend(m_request, m_result);
    }

    // Place Sell Stop order
    bool SellStop(double volume, double price, string symbol = NULL)
    {
        if(symbol == NULL)
            symbol = _Symbol;

        ZeroMemory(m_request);
        ZeroMemory(m_result);

        m_request.action = TRADE_ACTION_PENDING;
        m_request.symbol = symbol;
        m_request.volume = volume;
        m_request.type = ORDER_TYPE_SELL_STOP;
        m_request.price = price;
        m_request.type_time = ORDER_TIME_GTC;
        m_request.magic = m_magic;
        m_request.comment = "Sell Stop";

        return OrderSend(m_request, m_result);
    }

    // Modify position SL/TP
    bool ModifySLTP(ulong ticket, double sl = 0, double tp = 0)
    {
        if(!PositionSelectByTicket(ticket))
            return false;

        ZeroMemory(m_request);
        ZeroMemory(m_result);

        m_request.action = TRADE_ACTION_SLTP;
        m_request.position = ticket;
        m_request.symbol = PositionGetString(POSITION_SYMBOL);

        if(sl > 0)
            m_request.sl = sl;
        if(tp > 0)
            m_request.tp = tp;

        return OrderSend(m_request, m_result);
    }

    // Delete pending order
    bool DeleteOrder(ulong ticket)
    {
        ZeroMemory(m_request);
        ZeroMemory(m_result);

        m_request.action = TRADE_ACTION_REMOVE;
        m_request.order = ticket;

        return OrderSend(m_request, m_result);
    }

    // Get last result
    MqlTradeResult GetResult() { return m_result; }

    // Get last error
    uint GetError() { return m_result.retcode; }
};
```

---

## Best Practices

### 1. Always Zero-Initialize Structures

```mql5
MqlTradeRequest request = {};
MqlTradeResult result = {};

// Or use ZeroMemory
ZeroMemory(request);
ZeroMemory(result);
```

### 2. Validate Parameters Before Sending

```mql5
bool ValidateTradeRequest(const MqlTradeRequest &request)
{
    // Check symbol
    if(request.symbol == NULL || request.symbol == "")
        return false;

    // Check volume
    double minLot = SymbolInfoDouble(request.symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(request.symbol, SYMBOL_VOLUME_MAX);

    if(request.volume < minLot || request.volume > maxLot)
        return false;

    // Check action type
    if(request.action < TRADE_ACTION_DEAL || request.action > TRADE_ACTION_CLOSE_BY)
        return false;

    return true;
}
```

### 3. Always Check Return Codes

```mql5
if(!OrderSend(request, result))
{
    Print("OrderSend failed. Error: ", GetLastError());
    Print("Return code: ", result.retcode);
    Print("Comment: ", result.comment);
    return false;
}

if(result.retcode != TRADE_RETCODE_DONE &&
   result.retcode != TRADE_RETCODE_PLACED)
{
    Print("Trade failed with code: ", result.retcode);
    return false;
}
```

### 4. Normalize Prices and Volumes

```mql5
double NormalizePrice(string symbol, double price)
{
    int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
    return NormalizeDouble(price, digits);
}

double NormalizeVolume(string symbol, double volume)
{
    double lotStep = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
    double minLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);

    // Round to step
    volume = MathFloor(volume / lotStep) * lotStep;
    volume = MathMax(volume, minLot);
    volume = MathMin(volume, maxLot);

    int stepDigits = (int)MathCeil(-MathLog10(lotStep));
    return NormalizeDouble(volume, stepDigits);
}
```

### 5. Handle Requotes Gracefully

```mql5
bool SendOrderWithRetry(MqlTradeRequest &request, int maxRetries = 3)
{
    for(int i = 0; i < maxRetries; i++)
    {
        MqlTradeResult result = {};
        ZeroMemory(result);

        if(OrderSend(request, result))
        {
            return true;
        }

        // Check for requote
        if(result.retcode == TRADE_RETCODE_REQUOTE)
        {
            Print("Requote... retry ", i + 1);
            Sleep(100);  // Wait 100ms

            // Update price for market orders
            if(request.action == TRADE_ACTION_DEAL)
            {
                if(request.type == ORDER_TYPE_BUY)
                    request.price = SymbolInfoDouble(request.symbol, SYMBOL_ASK);
                else if(request.type == ORDER_TYPE_SELL)
                    request.price = SymbolInfoDouble(request.symbol, SYMBOL_BID);
            }

            continue;
        }

        // Other errors - don't retry
        break;
    }

    return false;
}
```

---

## Error Handling

### Common Return Codes

| Code | Name | Description | Action |
|------|------|-------------|--------|
| 0 | TRADE_RETCODE_DONE | Success | Continue |
| 10004 | TRADE_RETCODE_REQUOTE | Requote | Update price, retry |
| 10006 | TRADE_RETCODE_REJECT | Request rejected | Check parameters |
| 10013 | TRADE_RETCODE_INVALID | Invalid request | Validate all fields |
| 10014 | TRADE_RETCODE_INVALID_VOLUME | Invalid volume | Check volume limits |
| 10015 | TRADE_RETCODE_INVALID_PRICE | Invalid price | Check price validity |
| 10016 | TRADE_RETCODE_INVALID_STOPS | Invalid stops | Check stop levels |
| 10019 | TRADE_RETCODE_NO_MONEY | Insufficient funds | Reduce volume |
| 10026 | TRADE_RETCODE_AUTOTRADE_DISABLE | Autotrading disabled | Enable autotrading |

### Error Handler Function

```mql5
string GetTradeErrorText(uint retcode)
{
    switch(retcode)
    {
        case 0:
            return "Success";
        case 10004:
            return "Requote";
        case 10006:
            return "Request rejected";
        case 10013:
            return "Invalid request";
        case 10014:
            return "Invalid volume";
        case 10015:
            return "Invalid price";
        case 10016:
            return "Invalid stops";
        case 10017:
            return "Trade disabled";
        case 10018:
            return "Market closed";
        case 10019:
            return "Insufficient funds";
        case 10026:
            return "Autotrading disabled";
        case 10027:
            return "Autotrading disabled by client";
        default:
            return "Unknown error " + IntegerToString(retcode);
    }
}

bool HandleTradeResult(const MqlTradeResult &result)
{
    if(result.retcode == TRADE_RETCODE_DONE ||
       result.retcode == TRADE_RETCODE_PLACED)
    {
        return true;
    }

    Print("Trade failed: ", GetTradeErrorText(result.retcode));

    if(result.comment != "")
        Print("Server comment: ", result.comment);

    return false;
}
```

---

## Related Constants

### Order Types

See [Trading Constants](./trading_constants.md) for complete order type enumerations.

### Order Filling Types

- `ORDER_FILLING_FOK` - Fill or Kill
- `ORDER_FILLING_IOC` - Immediate or Cancel
- `ORDER_FILLING_RETURN` - Return

### Order Expiration Types

- `ORDER_TIME_GTC` - Good Till Cancelled
- `ORDER_TIME_DAY` - Day order
- `ORDER_TIME_SPECIFIED` - Specified date
- `ORDER_TIME_SPECIFIED_DAY` - Specified day

### Position Types

- `POSITION_TYPE_BUY` - Buy position
- `POSITION_TYPE_SELL` - Sell position

---

## See Also

- [Trading Constants](./trading_constants.md) - Complete trading reference
- [Trade Functions](./trading_functions.md) - Order execution functions
- [Order Functions](./order_functions.md) - Order management
- [OrderSend](./ordersend.md) - Send trade requests
- [OrderCheck](./ordercheck.md) - Validate trade requests
