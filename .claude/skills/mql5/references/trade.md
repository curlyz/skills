---
title: Trade Classes
source: https://www.mql5.com/en/docs/standardlibrary/tradeclasses
category: standardlibrary
section: tradeclasses
fetched: 2025-02-01
---

# Trade Classes

**Source:** [https://www.mql5.com/en/docs/standardlibrary/tradeclasses](https://www.mql5.com/en/docs/standardlibrary/tradeclasses)

## Table of Contents

- [Overview](#overview)
- [Available Classes](#available-classes)
- [CTrade Class](#ctrade-class)
- [Usage Examples](#usage-examples)
- [Best Practices](#best-practices)
- [See Also](#see-also)

## Overview

The MQL5 Standard Library includes specialized classes for trading operations that simplify development of Expert Advisors. These classes provide:

- High-level abstraction for trading operations
- Automatic parameter validation
- Built-in error handling
- Simplified position and order management
- Consistent interface across different trade operations

**Location:** The trade classes are located in the `Include\Trade\` folder of the MQL5 terminal directory.

**Key Benefits:**

- Save development time with pre-built functionality
- Reduce boilerplate code
- Handle complex edge cases automatically
- Consistent error handling patterns

## Available Classes

| Class | Description |
|-------|-------------|
| `CTrade` | Main class for trade operations execution |
| `CPositionInfo` | Class for working with open position properties |
| `COrderInfo` | Class for working with pending order properties |
| `CHistoryOrderInfo` | Class for working with history order properties |
| `CDealInfo` | Class for working with history deal properties |
| `CAccountInfo` | Class for working with trade account properties |
| `CSymbolInfo` | Class for working with trade instrument properties |
| `CTerminalInfo` | Class for getting terminal environment properties |

## CTrade Class

The `CTrade` class is the most commonly used trade class, providing a simplified interface for all trading operations.

### Include and Initialize

```mql5
#include <Trade\Trade.mqh>

// Create trade object
CTrade trade;
```

### Basic Configuration

```mql5
// Set expert magic number
trade.SetExpertMagicNumber(123456);

// Set deviation (slippage) in points
trade.SetDeviationInPoints(10);

// Set margin mode
trade.SetMarginMode();

// Set type filling (ORDER_FILLING_FOK, ORDER_FILLING_IOC, etc.)
trade.SetTypeFilling(ORDER_FILLING_RETURN);

// Set async mode (true/false)
trade.SetAsyncMode(false);
```

### Opening Positions

#### Buy Position

```mql5
#include <Trade\Trade.mqh>

CTrade trade;

// Simple buy at market
if(trade.Buy(0.1, _Symbol)) {
    Print("Buy position opened. Ticket: ", trade.ResultOrder());
} else {
    Print("Buy failed. Error: ", GetLastError());
    Print("Retcode: ", trade.ResultRetcode());
    Print("Comment: ", trade.ResultComment());
}

// Buy with stop loss and take profit
double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
double sl = ask - 500 * _Point;
double tp = ask + 1000 * _Point;

if(trade.Buy(0.1, _Symbol, ask, sl, tp, "Buy with SL/TP")) {
    Print("Buy position opened with SL/TP");
}
```

#### Sell Position

```mql5
#include <Trade\Trade.mqh>

CTrade trade;

// Simple sell at market
if(trade.Sell(0.1, _Symbol)) {
    Print("Sell position opened. Ticket: ", trade.ResultOrder());
} else {
    Print("Sell failed. Error: ", GetLastError());
}

// Sell with stop loss and take profit
double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
double sl = bid + 500 * _Point;
double tp = bid - 1000 * _Point;

if(trade.Sell(0.1, _Symbol, bid, sl, tp, "Sell with SL/TP")) {
    Print("Sell position opened with SL/TP");
}
```

### Placing Pending Orders

```mql5
#include <Trade\Trade.mqh>

CTrade trade;

// Buy Limit order (below current price)
double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
double price = NormalizeDouble(ask - 200 * _Point, _Digits);
double sl = NormalizeDouble(price - 500 * _Point, _Digits);
double tp = NormalizeDouble(price + 1000 * _Point, _Digits);

if(trade.BuyLimit(0.1, price, _Symbol, sl, tp, ORDER_TIME_GTC, 0, "Buy Limit")) {
    Print("Buy limit placed. Ticket: ", trade.ResultOrder());
}

// Sell Stop order (above current price)
double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
price = NormalizeDouble(bid + 200 * _Point, _Digits);
sl = NormalizeDouble(price + 500 * _Point, _Digits);
tp = NormalizeDouble(price - 1000 * _Point, _Digits);

if(trade.SellStop(0.1, price, _Symbol, sl, tp, ORDER_TIME_GTC, 0, "Sell Stop")) {
    Print("Sell stop placed. Ticket: ", trade.ResultOrder());
}
```

### Modifying Positions

```mql5
#include <Trade\Trade.mqh>

CTrade trade;

ulong positionTicket = 123456;

// Select position to modify
if(PositionSelectByTicket(positionTicket)) {
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double newSL = NormalizeDouble(openPrice - 500 * _Point, _Digits);
    double newTP = NormalizeDouble(openPrice + 1000 * _Point, _Digits);

    // Modify position
    if(trade.PositionModify(positionTicket, newSL, newTP)) {
        Print("Position modified successfully");
    } else {
        Print("Failed to modify position. Error: ", GetLastError());
    }
}
```

### Closing Positions

```mql5
#include <Trade\Trade.mqh>

CTrade trade;

ulong positionTicket = 123456;

// Close position completely
if(trade.PositionClose(positionTicket)) {
    Print("Position closed successfully");
} else {
    Print("Failed to close position. Error: ", GetLastError());
}

// Close partial volume (0.05 lots)
if(trade.PositionClosePartial(positionTicket, 0.05)) {
    Print("Partial position closed");
}

// Close all positions for a symbol
if(trade.PositionClose(_Symbol)) {
    Print("All positions for ", _Symbol, " closed");
}

// Close opposite positions (hedging)
if(trade.PositionCloseBy(positionTicket1, positionTicket2)) {
    Print("Opposite positions closed");
}
```

### Modifying and Deleting Orders

```mql5
#include <Trade\Trade.mqh>

CTrade trade;

ulong orderTicket = 789012;

// Modify pending order price
double newPrice = NormalizeDouble(SymbolInfoDouble(_Symbol, SYMBOL_ASK) - 100 * _Point, _Digits);
if(trade.OrderModify(orderTicket, newPrice)) {
    Print("Order modified successfully");
}

// Delete pending order
if(trade.OrderDelete(orderTicket)) {
    Print("Order deleted successfully");
} else {
    Print("Failed to delete order. Error: ", GetLastError());
}
```

## Usage Examples

### Complete Expert Advisor Template

```mql5
#include <Trade\Trade.mqh>

// Input parameters
input double LotSize = 0.1;
input int StopLossPoints = 500;
input int TakeProfitPoints = 1000;
input long MagicNumber = 123456;

CTrade trade;

//+------------------------------------------------------------------+
//| Expert initialization function                                     |
//+------------------------------------------------------------------+
int OnInit() {
    // Configure trade object
    trade.SetExpertMagicNumber(MagicNumber);
    trade.SetDeviationInPoints(10);
    trade.SetTypeFilling(ORDER_FILLING_RETURN);

    Print("EA initialized successfully");
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick() {
    // Check if we already have a position
    if(HasOpenPosition()) {
        return;
    }

    // Simple trading logic - buy on every tick for demo
    OpenBuyPosition();
}

//+------------------------------------------------------------------+
//| Check if we have an open position                                 |
//+------------------------------------------------------------------+
bool HasOpenPosition() {
    for(int i = 0; i < PositionsTotal(); i++) {
        if(PositionGetSymbol(i) == _Symbol) {
            ulong magic = PositionGetInteger(POSITION_MAGIC);
            if(magic == MagicNumber) {
                return true;
            }
        }
    }
    return false;
}

//+------------------------------------------------------------------+
//| Open a buy position with SL/TP                                    |
//+------------------------------------------------------------------+
void OpenBuyPosition() {
    double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    double sl = NormalizeDouble(ask - StopLossPoints * _Point, _Digits);
    double tp = NormalizeDouble(ask + TakeProfitPoints * _Point, _Digits);

    if(trade.Buy(LotSize, _Symbol, ask, sl, tp, "EA Position")) {
        Print("Position opened. Ticket: ", trade.ResultOrder());
    } else {
        Print("Failed to open position. Error: ", trade.ResultRetcode());
    }
}
```

### Position Info Class Usage

```mql5
#include <Trade\PositionInfo.mqh>

CPositionInfo positionInfo;

// Iterate through positions
for(int i = 0; i < PositionsTotal(); i++) {
    // Select position by index
    if(positionInfo.SelectByIndex(i)) {
        Print("Position Info:");
        Print("  Ticket: ", positionInfo.Ticket());
        Print("  Symbol: ", positionInfo.Symbol());
        Print("  Type: ", positionInfo.Type());
        Print("  Volume: ", positionInfo.Volume());
        Print("  Price Open: ", positionInfo.PriceOpen());
        Print("  Stop Loss: ", positionInfo.StopLoss());
        Print("  Take Profit: ", positionInfo.TakeProfit());
        Print("  Profit: ", positionInfo.Profit());
        Print("  Magic: ", positionInfo.Magic());
    }
}

// Select position by ticket
ulong ticket = 123456;
if(positionInfo.Select(ticket)) {
    Print("Selected position: ", positionInfo.Symbol());
}
```

### Order Info Class Usage

```mql5
#include <Trade\OrderInfo.mqh>

COrderInfo orderInfo;

// Iterate through pending orders
for(int i = 0; i < OrdersTotal(); i++) {
    // Select order by index
    if(orderInfo.SelectByIndex(i)) {
        Print("Order Info:");
        Print("  Ticket: ", orderInfo.Ticket());
        Print("  Symbol: ", orderInfo.Symbol());
        Print("  Type: ", orderInfo.OrderType());
        Print("  Volume: ", orderInfo.VolumeCurrent());
        Print("  Price: ", orderInfo.PriceOpen());
        Print("  Stop Loss: ", orderInfo.StopLoss());
        Print("  Take Profit: ", orderInfo.TakeProfit());
    }
}
```

### Account Info Class Usage

```mql5
#include <Trade\AccountInfo.mqh>

CAccountInfo accountInfo;

void PrintAccountInfo() {
    Print("Account Info:");
    Print("  Name: ", accountInfo.Name());
    Print("  Currency: ", accountInfo.Currency());
    Print("  Balance: ", accountInfo.Balance());
    Print("  Equity: ", accountInfo.Equity());
    Print("  Margin: ", accountInfo.Margin());
    Print("  Free Margin: ", accountInfo.FreeMargin());
    Print("  Margin Level: ", accountInfo.MarginLevel());
    Print("  Leverage: ", accountInfo.Leverage());
    Print("  Trade Mode: ", accountInfo.TradeMode());
}
```

### Symbol Info Class Usage

```mql5
#include <Trade\SymbolInfo.mqh>

CSymbolInfo symbolInfo;

// Select symbol
symbolInfo.Name(_Symbol);
symbolInfo.RefreshRates();

void PrintSymbolInfo() {
    Print("Symbol Info:");
    Print("  Name: ", symbolInfo.Name());
    Print("  Bid: ", symbolInfo.Bid());
    Print("  Ask: ", symbolInfo.Ask());
    Print("  Point: ", symbolInfo.Point());
    Print("  Digits: ", symbolInfo.Digits());
    Print("  Spread: ", symbolInfo.Spread());
    Print("  Lot Min: ", symbolInfo.LotMin());
    Print("  Lot Max: ", symbolInfo.LotMax());
    Print("  Lot Step: ", symbolInfo.LotStep());
    Print("  Trade Mode: ", symbolInfo.TradeMode());
}
```

## Best Practices

### 1. Always Initialize Trade Object

```mql5
CTrade trade;

int OnInit() {
    // Set magic number to identify your EA's trades
    trade.SetExpertMagicNumber(123456);

    // Set acceptable slippage
    trade.SetDeviationInPoints(10);

    // Set filling mode
    trade.SetTypeFilling(ORDER_FILLING_RETURN);

    return INIT_SUCCEEDED;
}
```

### 2. Check Return Values

```mql5
// Always check if operation succeeded
if(trade.Buy(0.1, _Symbol)) {
    Print("Success. Order ticket: ", trade.ResultOrder());
    Print("Deal ticket: ", trade.ResultDeal());
} else {
    Print("Failed. Retcode: ", trade.ResultRetcode());
    Print("Error: ", GetLastError());
    Print("Comment: ", trade.ResultComment());
}
```

### 3. Use Info Classes for Data Access

```mql5
// Good - Use info classes for cleaner code
CPositionInfo position;
if(position.Select(ticket)) {
    double profit = position.Profit();
    Print("Position profit: ", profit);
}

// Avoid - Direct property access is more verbose
if(PositionSelectByTicket(ticket)) {
    double profit = PositionGetDouble(POSITION_PROFIT);
    Print("Position profit: ", profit);
}
```

### 4. Validate Before Trading

```mql5
CAccountInfo accountInfo;
CSymbolInfo symbolInfo;

symbolInfo.Name(_Symbol);

// Check account status
if(accountInfo.TradeAllowed() == false) {
    Print("Trading is not allowed");
    return;
}

// Check symbol status
if(symbolInfo.TradeMode() == SYMBOL_TRADE_MODE_DISABLED) {
    Print("Trading disabled for this symbol");
    return;
}

// Check free margin
if(accountInfo.FreeMarginCheck(_Symbol, ORDER_TYPE_BUY, 0.1) <= 0) {
    Print("Not enough free margin");
    return;
}
```

### 5. Handle Asynchronous Operations

```mql5
// For async operations
trade.SetAsyncMode(true);

if(trade.Buy(0.1, _Symbol)) {
    // With async mode, true means request was sent, not executed
    // Use OnTradeTransaction() handler to track completion
    Print("Order request sent. Request ID: ", trade.ResultRequestId());
}

//+------------------------------------------------------------------+
//| Handle trade transactions                                         |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction& trans,
                        const MqlTradeRequest& request,
                        const MqlTradeResult& result) {
    // Check if transaction matches our async request
    if(trans.request_id == trade.ResultRequestId()) {
        if(trans.type == TRADE_TRANSACTION_DEAL_ADD) {
            Print("Async order executed. Deal: ", trans.deal);
        }
    }
}
```

## See Also

- [Trading Functions](trading_functions.md) - Low-level trading functions
- [OrderSend](ordersend.md) - Direct order execution
- [Market Information](market_info.md) - Symbol properties
- [Account Information](account_info.md) - Account data
- [Trade Actions](trade_actions.md) - Trade action types

**Official Documentation:** [MQL5 Trade Classes](https://www.mql5.com/en/docs/standardlibrary/tradeclasses)
