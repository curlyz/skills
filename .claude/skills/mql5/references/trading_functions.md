---
title: Trading Functions
source: https://www.mql5.com/en/docs/trading
category: trading
fetched: 2025-02-01
---

# Trading Functions

**Source:** [https://www.mql5.com/en/docs/trading](https://www.mql5.com/en/docs/trading)

## Table of Contents

- [Overview](#overview)
- [Basic Trading Concepts](#basic-trading-concepts)
- [Trade Request Functions](#trade-request-functions)
- [Position Management Functions](#position-management-functions)
- [Order Management Functions](#order-management-functions)
- [History Access Functions](#history-access-functions)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [See Also](#see-also)

## Overview

This group of functions is intended for managing trading activities in MQL5. These functions allow you to:

- Send trade requests to the server
- Check margin and profit calculations
- Manage open positions
- Work with pending orders
- Access trading history

## Basic Trading Concepts

Before you proceed to study the trade functions of the platform, you must have a clear understanding of the basic terms: order, deal and position:

- An **order** is an instruction given to a broker to buy or sell a financial instrument. There are two main types of orders: Market and Pending. In addition, there are special Take Profit and Stop Loss levels.
- A **deal** is the commercial exchange (buying or selling) of a financial security. Buying is executed at the demand price (Ask), and Sell is performed at the supply price (Bid). A deal can be opened as a result of market order execution or pending order triggering. Note that in some cases, execution of an order can result in several deals.
- A **position** is a trade obligation, i.e. the number of bought or sold contracts of a financial instrument. A long position is financial security bought expecting the security price go higher. A short position is an obligation to supply a security expecting the price will fall in future.

**Important Notes:**

- Trading functions can be used in Expert Advisors and scripts.
- Trading functions can be called only if in the properties of the Expert Advisor or script the "Allow live trading" checkbox is enabled.
- Trading can be allowed or prohibited depending on various factors described in the [Trade Permission](https://www.mql5.com/en/docs/runtime/tradepermission) section.

## Trade Request Functions

Functions for sending and checking trade requests:

| Function | Description |
|----------|-------------|
| `OrderSend` | Sends trade requests to a server |
| `OrderSendAsync` | Asynchronously sends trade requests without waiting for response |
| `OrderCheck` | Checks if there are enough funds to execute the required trade operation |
| `OrderCalcMargin` | Calculates the margin required for the specified order type |
| `OrderCalcProfit` | Calculates the profit based on the parameters passed |

### Checking Order Before Sending

```mql5
// Prepare request
MqlTradeRequest request = {};
MqlTradeResult result = {};

request.action = TRADE_ACTION_DEAL;
request.symbol = _Symbol;
request.volume = 0.1;
request.type = ORDER_TYPE_BUY;
request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
request.comment = "Buy order";

// Check if we have enough funds
MqlTradeCheckResult checkResult;
if(!OrderCheck(request, checkResult)) {
    Print("Order check failed: ", checkResult.comment);
    return;
}

// Calculate required margin
double margin;
if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, 0.1, request.price, margin)) {
    Print("Failed to calculate margin");
    return;
}

Print("Required margin: ", margin);

// Send the order
if(!OrderSend(request, result)) {
    Print("Order send failed: ", result.comment);
    return;
}

Print("Order sent successfully. Ticket: ", result.order);
```

## Position Management Functions

Functions for working with open positions:

| Function | Description |
|----------|-------------|
| `PositionsTotal` | Returns the number of open positions |
| `PositionGetSymbol` | Returns the symbol corresponding to the open position |
| `PositionSelect` | Chooses an open position for further working with it |
| `PositionSelectByTicket` | Selects a position to work with by the ticket number |
| `PositionGetTicket` | Returns the ticket of the position with the specified index |
| `PositionGetInteger` | Returns the requested property of an open position (datetime or int) |
| `PositionGetDouble` | Returns the requested property of an open position (double) |
| `PositionGetString` | Returns the requested property of an open position (string) |

### Iterating Through Positions

```mql5
// Get total number of positions
int totalPositions = PositionsTotal();

Print("Total open positions: ", totalPositions);

// Iterate through all positions
for(int i = 0; i < totalPositions; i++) {
    ulong ticket = PositionGetTicket(i);
    if(ticket == 0) continue;

    string symbol = PositionGetString(POSITION_SYMBOL);
    double volume = PositionGetDouble(POSITION_VOLUME);
    ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    double profit = PositionGetDouble(POSITION_PROFIT);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);

    Print("Ticket: ", ticket, " Symbol: ", symbol,
          " Type: ", type, " Volume: ", volume,
          " Open Price: ", openPrice, " Profit: ", profit);
}
```

### Selecting Position by Ticket

```mql5
ulong ticket = 123456;

// Select position by ticket
if(PositionSelectByTicket(ticket)) {
    string symbol = PositionGetString(POSITION_SYMBOL);
    double sl = PositionGetDouble(POSITION_SL);
    double tp = PositionGetDouble(POSITION_TP);

    Print("Position selected: ", symbol);
    Print("Stop Loss: ", sl, " Take Profit: ", tp);
}
```

## Order Management Functions

Functions for working with pending orders:

| Function | Description |
|----------|-------------|
| `OrdersTotal` | Returns the number of pending orders |
| `OrderGetTicket` | Return the ticket of a corresponding order |
| `OrderSelect` | Selects an order for further working with it |
| `OrderGetInteger` | Returns the requested property of the order (datetime or int) |
| `OrderGetDouble` | Returns the requested property of the order (double) |
| `OrderGetString` | Returns the requested property of the order (string) |

### Iterating Through Pending Orders

```mql5
// Get total number of pending orders
int totalOrders = OrdersTotal();

Print("Total pending orders: ", totalOrders);

// Iterate through all orders
for(int i = 0; i < totalOrders; i++) {
    ulong ticket = OrderGetTicket(i);
    if(ticket == 0) continue;

    string symbol = OrderGetString(ORDER_SYMBOL);
    double volume = OrderGetDouble(ORDER_VOLUME_START);
    ENUM_ORDER_TYPE type = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);
    double price = OrderGetDouble(ORDER_PRICE_OPEN);

    Print("Ticket: ", ticket, " Symbol: ", symbol,
          " Type: ", type, " Volume: ", volume,
          " Price: ", price);
}
```

## History Access Functions

Functions for accessing trading history:

| Function | Description |
|----------|-------------|
| `HistorySelect` | Retrieves the history of transactions and orders for the specified period |
| `HistorySelectByPosition` | Requests the history of deals with a specified position identifier |
| `HistoryOrdersTotal` | Returns the number of orders in the history |
| `HistoryOrderSelect` | Selects an order in the history for further working with it |
| `HistoryOrderGetTicket` | Returns the order ticket of a corresponding order in the history |
| `HistoryOrderGetInteger` | Returns the requested property of a history order (datetime or int) |
| `HistoryOrderGetDouble` | Returns the requested property of a history order (double) |
| `HistoryOrderGetString` | Returns the requested property of a history order (string) |
| `HistoryDealsTotal` | Returns the number of deals in the history |
| `HistoryDealSelect` | Selects a deal in the history for further working with it |
| `HistoryDealGetTicket` | Returns a ticket of a corresponding deal in the history |
| `HistoryDealGetInteger` | Returns the requested property of a history deal (datetime or int) |
| `HistoryDealGetDouble` | Returns the requested property of a history deal (double) |
| `HistoryDealGetString` | Returns the requested property of a history deal (string) |

### Requesting Order History

```mql5
// Select history for the last day
datetime from = TimeCurrent() - PeriodSeconds(PERIOD_D1);
datetime to = TimeCurrent();

if(!HistorySelect(from, to)) {
    Print("Failed to select history");
    return;
}

// Get total history orders
int totalHistoryOrders = HistoryOrdersTotal();
Print("History orders: ", totalHistoryOrders);

// Iterate through history orders
for(int i = 0; i < totalHistoryOrders; i++) {
    ulong ticket = HistoryOrderGetTicket(i);
    if(ticket == 0) continue;

    ENUM_ORDER_TYPE type = (ENUM_ORDER_TYPE)HistoryOrderGetInteger(ticket, ORDER_TYPE);
    datetime timeSetup = (datetime)HistoryOrderGetInteger(ticket, ORDER_TIME_SETUP);
    double volume = HistoryOrderGetDouble(ticket, ORDER_VOLUME_INITIAL);

    Print("Order ", ticket, " Type: ", type,
          " Time: ", TimeToString(timeSetup),
          " Volume: ", volume);
}
```

### Requesting Deal History

```mql5
// Select history for the current week
datetime from = TimeCurrent() - PeriodSeconds(PERIOD_W1);
datetime to = TimeCurrent();

if(!HistorySelect(from, to)) {
    Print("Failed to select history");
    return;
}

// Get total deals
int totalDeals = HistoryDealsTotal();
Print("Total deals: ", totalDeals);

// Calculate total profit
double totalProfit = 0;

for(int i = 0; i < totalDeals; i++) {
    ulong ticket = HistoryDealGetTicket(i);
    if(ticket == 0) continue;

    double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
    double volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);
    ENUM_DEAL_TYPE type = (ENUM_DEAL_TYPE)HistoryDealGetInteger(ticket, DEAL_TYPE);

    totalProfit += profit;

    Print("Deal ", ticket, " Type: ", type,
          " Volume: ", volume, " Profit: ", profit);
}

Print("Total profit for period: ", totalProfit);
```

## Practical Examples

### Check Trading Conditions

```mql5
bool IsTradingAllowed() {
    // Check if trading is allowed in terminal
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) {
        Print("Trading is disabled in terminal");
        return false;
    }

    // Check if trading is allowed for the account
    if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT)) {
        Print("Trading is disabled for account");
        return false;
    }

    // Check if trading is allowed for the symbol
    if((ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) == SYMBOL_TRADE_MODE_DISABLED) {
        Print("Trading is disabled for symbol");
        return false;
    }

    return true;
}
```

### Close All Positions

```mql5
void CloseAllPositions() {
    int total = PositionsTotal();

    // Iterate backwards to safely remove positions
    for(int i = total - 1; i >= 0; i--) {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0) continue;

        MqlTradeRequest request = {};
        MqlTradeResult result = {};

        request.action = TRADE_ACTION_DEAL;
        request.position = ticket;
        request.symbol = PositionGetString(POSITION_SYMBOL);
        request.volume = PositionGetDouble(POSITION_VOLUME);
        request.type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY
                       ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
        request.price = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY
                        ? SymbolInfoDouble(request.symbol, SYMBOL_BID)
                        : SymbolInfoDouble(request.symbol, SYMBOL_ASK);
        request.deviation = 10;
        request.magic = 123456;
        request.comment = "Close all";

        // Send close request
        if(!OrderSend(request, result)) {
            Print("Failed to close position ", ticket, ": ", result.comment);
        } else {
            Print("Position ", ticket, " closed successfully");
        }
    }
}
```

### Count Positions by Symbol

```mql5
int CountPositionsBySymbol(string symbolName) {
    int count = 0;
    int total = PositionsTotal();

    for(int i = 0; i < total; i++) {
        if(PositionGetSymbol(i) == symbolName) {
            count++;
        }
    }

    return count;
}
```

## Best Practices

### 1. Always Check Before Sending

```mql5
// Good practice - check before sending
MqlTradeCheckResult checkResult;
if(OrderCheck(request, checkResult)) {
    OrderSend(request, result);
} else {
    Print("Order check failed: ", checkResult.comment);
}
```

### 2. Validate Return Codes

```mql5
// Always check the return code
if(OrderSend(request, result)) {
    if(result.retcode == TRADE_RETCODE_DONE) {
        Print("Order executed successfully");
    } else if(result.retcode == TRADE_RETCODE_PLACED) {
        Print("Order placed successfully");
    } else {
        Print("Order result code: ", result.retcode, " - ", result.comment);
    }
} else {
    Print("OrderSend failed: ", result.retcode, " - ", result.comment);
}
```

### 3. Use Proper Magic Numbers

```mql5
// Define unique magic number for your EA
input long EA_MAGIC = 123456;

// Set magic number in request
request.magic = EA_MAGIC;
```

### 4. Handle Errors Gracefully

```mql5
if(!OrderSend(request, result)) {
    // Log error details
    Print("OrderSend error:");
    Print("Return code: ", result.retcode);
    Print("Comment: ", result.comment);

    // Specific error handling
    switch(result.retcode) {
        case TRADE_RETCODE_NO_MONEY:
            Print("Not enough money");
            break;
        case TRADE_RETCODE_MARKET_CLOSED:
            Print("Market is closed");
            break;
        case TRADE_RETCODE_REQUOTE:
            Print("Requote received");
            break;
    }
}
```

## See Also

- [Market Information](market_info.md) - Symbol properties and market data
- [Account Information](account_info.md) - Account data and properties
- [Trade Actions](trade_actions.md) - Detailed trade action types
- [Trading Constants](trading_constants.md) - Trading-related constants and enumerations
- [OrderSend](ordersend.md) - Detailed OrderSend function documentation
- [Trade Classes](trade.md) - Standard Library trading classes

**Official Documentation:** [MQL5 Trade Functions](https://www.mql5.com/en/docs/trading)
