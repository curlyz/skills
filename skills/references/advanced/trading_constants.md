# Trading Constants - MQL5 Reference

Complete reference for all trading-related constants, enumerations, and structures in MQL5.

## Table of Contents

- [Overview](#overview)
- [Trade Operation Types](#trade-operation-types)
- [Order Types](#order-types)
- [Order Filling Types](#order-filling-types)
- [Order Expiration Types](#order-expiration-types)
- [Return Codes](#return-codes)
- [Position Properties](#position-properties)
- [Order Properties](#order-properties)
- [Deal Properties](#deal-properties)

---

## Overview

MQL5 uses numerous constants, enumerations, and structures to define trade operations, order types, and their properties. This reference provides a comprehensive guide to all trading-related constants.

### Main Constant Groups

1. **Trade Operation Types** - Define the action to perform
2. **Order Types** - Specify the type of order (market, pending, etc.)
3. **Filling Types** - Define how orders are filled
4. **Expiration Types** - Control order expiration
5. **Return Codes** - Server response codes
6. **Properties** - Order, position, and deal properties

---

## Trade Operation Types

### ENUM_TRADE_REQUEST_ACTIONS

Trade operation types used in `MqlTradeRequest.action` field.

| Constant | Value | Description |
|----------|-------|-------------|
| `TRADE_ACTION_DEAL` | 1 | Place a market order for instant execution |
| `TRADE_ACTION_PENDING` | 2 | Place a pending order |
| `TRADE_ACTION_SLTP` | 3 | Modify Stop Loss and Take Profit values of an open position |
| `TRADE_ACTION_MODIFY` | 4 | Modify parameters of a pending order |
| `TRADE_ACTION_REMOVE` | 5 | Delete a pending order |
| `TRADE_ACTION_CLOSE_BY` | 6 | Close a position by an opposite position |

### Usage Example

```mql5
MqlTradeRequest request = {};

// Market order
request.action = TRADE_ACTION_DEAL;

// Pending order
request.action = TRADE_ACTION_PENDING;

// Modify Stop Loss/Take Profit
request.action = TRADE_ACTION_SLTP;

// Delete pending order
request.action = TRADE_ACTION_REMOVE;

// Close by opposite position
request.action = TRADE_ACTION_CLOSE_BY;
```

---

## Order Types

### ENUM_ORDER_TYPE

Order types used for trading operations.

#### Market Orders

| Constant | Value | Description |
|----------|-------|-------------|
| `ORDER_TYPE_BUY` | 0 | Buy market order |
| `ORDER_TYPE_SELL` | 1 | Sell market order |

#### Pending Orders

| Constant | Value | Description |
|----------|-------|-------------|
| `ORDER_TYPE_BUY_LIMIT` | 2 | Buy Limit order (placed below current price) |
| `ORDER_TYPE_SELL_LIMIT` | 3 | Sell Limit order (placed above current price) |
| `ORDER_TYPE_BUY_STOP` | 4 | Buy Stop order (placed above current price) |
| `ORDER_TYPE_SELL_STOP` | 5 | Sell Stop order (placed below current price) |
| `ORDER_TYPE_BUY_STOP_LIMIT` | 6 | Buy Stop Limit order (Stop order that activates a Limit order) |
| `ORDER_TYPE_SELL_STOP_LIMIT` | 7 | Sell Stop Limit order (Stop order that activates a Limit order) |

#### Special Order Types

| Constant | Value | Description |
|----------|-------|-------------|
| `ORDER_TYPE_CLOSE_BY` | 8 | Close by opposite position |

### Visual Representation

```
Buy Stop Limit (6) ──────┐
                          │
                          ├─> Becomes Buy Limit at stoplimit price
                          │
Buy Limit (2) ──────┐     │
                    │     │
                    ├─────┴────< Current Market Price ─────┬─────┐
                    │                                       │     │
Buy Stop (4) ───────┘                                       │     │
                                                              │     │
Sell Limit (3) ───────────────────────────────────────────────┘     │
                                                                    │
Sell Stop Limit (7) ───────────────────────────────────────────────┤
                                                                    │
Sell Stop (5) ─────────────────────────────────────────────────────┘
```

### Usage Example

```mql5
// Market buy
request.type = ORDER_TYPE_BUY;
request.action = TRADE_ACTION_DEAL;

// Buy Limit at lower price
request.type = ORDER_TYPE_BUY_LIMIT;
request.action = TRADE_ACTION_PENDING;
request.price = Ask() - 100 * _Point;

// Sell Stop at higher price
request.type = ORDER_TYPE_SELL_STOP;
request.action = TRADE_ACTION_PENDING;
request.price = Bid() + 100 * _Point;

// Buy Stop Limit - complex two-stage order
request.type = ORDER_TYPE_BUY_STOP_LIMIT;
request.action = TRADE_ACTION_PENDING;
request.price = Ask() + 100 * _Point;       // Stop activation price
request.stoplimit = Ask() - 50 * _Point;    // Limit order price
```

---

## Order Filling Types

### ENUM_ORDER_TYPE_FILLING

Define how orders should be filled when executed.

| Constant | Value | Description |
|----------|-------|-------------|
| `ORDER_FILLING_FOK` | 0 | Fill or Kill - execute the entire volume immediately or cancel completely |
| `ORDER_FILLING_IOC` | 1 | Immediate or Cancel - execute available volume immediately, cancel the rest |
| `ORDER_FILLING_RETURN` | 2 | Return - allows partial execution with unfilled part returned to the client |

### Detailed Descriptions

#### ORDER_FILLING_FOK (Fill or Kill)

- **Requirement**: Entire order must be filled immediately
- **Behavior**: If complete volume is not available, order is canceled
- **Use Case**: When you need the exact volume or nothing at all
- **Example**: Large institutional trades requiring complete execution

```mql5
request.type_filling = ORDER_FILLING_FOK;
```

#### ORDER_FILLING_IOC (Immediate or Cancel)

- **Requirement**: Execute immediately with available volume
- **Behavior**: Partial fills allowed, remainder canceled
- **Use Case**: When speed is more important than complete execution
- **Example**: Scalping strategies, quick market entries

```mql5
request.type_filling = ORDER_FILLING_IOC;
```

#### ORDER_FILLING_RETURN (Return)

- **Requirement**: Place order in order book if not filled immediately
- **Behavior**: Partial fills allowed, remainder stays in order book
- **Use Case**: When you're willing to wait for execution
- **Example**: Large positions where partial execution is acceptable

```mql5
request.type_filling = ORDER_FILLING_RETURN;
```

### Which Filling Type to Use?

```mql5
// Determine appropriate filling type based on symbol
void SetFillingType(MqlTradeRequest &request, const string symbol)
{
    long fillingMode = SymbolInfoInteger(symbol, SYMBOL_FILLING_MODE);

    // Try different filling modes based on what's supported
    if((fillingMode & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK)
    {
        request.type_filling = ORDER_FILLING_FOK;
    }
    else if((fillingMode & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC)
    {
        request.type_filling = ORDER_FILLING_IOC;
    }
    else
    {
        request.type_filling = ORDER_FILLING_RETURN;
    }
}
```

---

## Order Expiration Types

### ENUM_ORDER_TYPE_TIME

Control when and how orders expire.

| Constant | Value | Description |
|----------|-------|-------------|
| `ORDER_TIME_GTC` | 0 | Good Till Cancelled - order valid until explicitly canceled |
| `ORDER_TIME_DAY` | 1 | Day order - valid until the end of the trading day |
| `ORDER_TIME_SPECIFIED` | 2 | Specified date - order valid until the specified expiration date |
| `ORDER_TIME_SPECIFIED_DAY` | 3 | Specified day - order valid until the end of the specified day |

### Detailed Descriptions

#### ORDER_TIME_GTC (Good Till Cancelled)

- **Behavior**: Order remains active until canceled or executed
- **Expiration**: None (until manually canceled)
- **Use Case**: Long-term pending orders

```mql5
request.type_time = ORDER_TIME_GTC;
request.expiration = 0;  // No expiration
```

#### ORDER_TIME_DAY

- **Behavior**: Order valid only for the current trading day
- **Expiration**: End of trading session
- **Use Case**: Intraday trading orders

```mql5
request.type_time = ORDER_TIME_DAY;
request.expiration = 0;  // Automatically set to end of day
```

#### ORDER_TIME_SPECIFIED

- **Behavior**: Order valid until a specific datetime
- **Expiration**: Custom datetime value
- **Use Case**: Time-limited orders

```mql5
request.type_time = ORDER_TIME_SPECIFIED;
request.expiration = TimeCurrent() + PeriodSeconds(PERIOD_D1);  // 24 hours from now
```

#### ORDER_TIME_SPECIFIED_DAY

- **Behavior**: Order valid until the end of the specified day
- **Expiration**: End of specified day
- **Use Case**: Multi-day orders with specific end date

```mql5
request.type_time = ORDER_TIME_SPECIFIED_DAY;
request.expiration = D'2025.12.31 23:59:59';  // Valid until end of 2025
```

### Usage Example

```mql5
// Place a pending order with expiration
MqlTradeRequest request = {};

request.action = TRADE_ACTION_PENDING;
request.symbol = _Symbol;
request.volume = 0.1;
request.type = ORDER_TYPE_BUY_STOP;
request.price = Ask() + 100 * _Point;

// Set expiration
request.type_time = ORDER_TIME_SPECIFIED;
request.expiration = TimeCurrent() + 86400;  // 24 hours from now
```

---

## Return Codes

### ENUM_TRADE_RETCODE

Return codes from the trade server after executing trade operations.

#### Success Codes

| Code | Name | Description |
|------|------|-------------|
| 0 | TRADE_RETCODE_DONE | Request completed successfully |
| 10008 | TRADE_RETCODE_PLACED | Order placed |
| 10009 | TRADE_RETCODE_DONE_PARTIAL | Request completed partially |
| 10010 | TRADE_RETCODE_ERROR_NO_ERROR | No errors |

#### Error Codes - Request Issues

| Code | Name | Description |
|------|------|-------------|
| 10004 | TRADE_RETCODE_REQUOTE | Requote |
| 10006 | TRADE_RETCODE_REJECT | Request rejected |
| 10007 | TRADE_RETCODE_CANCEL | Request canceled by trader |
| 10011 | TRADE_RETCODE_ERROR | Trade error |
| 10012 | TRADE_RETCODE_TIMEOUT | Request timeout |
| 10013 | TRADE_RETCODE_INVALID | Invalid request |
| 10014 | TRADE_RETCODE_INVALID_VOLUME | Invalid volume |
| 10015 | TRADE_RETCODE_INVALID_PRICE | Invalid price |
| 10016 | TRADE_RETCODE_INVALID_STOPS | Invalid stops |
| 10017 | TRADE_RETCODE_TRADE_DISABLED | Trade disabled |
| 10018 | TRADE_RETCODE_MARKET_CLOSED | Market closed |
| 10019 | TRADE_RETCODE_NO_MONEY | Insufficient funds |
| 10020 | TRADE_RETCODE_PRICE_CHANGED | Prices changed |
| 10021 | TRADE_RETCODE_NO_QUOTE | No quotes |
| 10022 | TRADE_RETCODE_INVALID_EXPIRATION | Invalid expiration |
| 10023 | TRADE_RETCODE_ORDER_STATE | Order state changed |
| 10024 | TRADE_RETCODE_TOO_MANY_REQUESTS | Too many requests |
| 10025 | TRADE_RETCODE_NO_CHANGES | No changes |
| 10026 | TRADE_RETCODE_AUTOTRADE_DISABLE | Autotrading disabled |
| 10027 | TRADE_RETCODE_AUTOTRADE_DISABLED_BY_CLIENT | Autotrading disabled by client |
| 10028 | TRADE_RETCODE_REQUEST_BLOCKED | Request blocked |
| 10029 | TRADE_RETCODE_CONNECTION_LOST | Connection lost |
| 10030 | TRADE_RETCODE_ONLY_FOR_REAL | Only for real accounts |
| 10031 | TRADE_RETCODE_POSITION_LIMIT | Position limit reached |
| 10032 | TRADE_RETCODE_PENDING_LIMIT | Pending order limit reached |
| 10033 | TRADE_RETCODE_VOLUME_LIMIT | Volume limit reached |
| 10034 | TRADE_RETCODE_POSITION_PROHIBITED | Position prohibited |
| 10035 | TRADE_RETCODE_CLOSE_BY_OPPPOSITE | Close by opposite prohibited |
| 10036 | TRADE_RETCODE_CLOSE_BY_MARKET | Close by market prohibited |

### Handling Return Codes

```mql5
bool CheckTradeResult(const MqlTradeResult &result)
{
    switch(result.retcode)
    {
        // Success cases
        case 0:          // TRADE_RETCODE_DONE
        case 10008:      // TRADE_RETCODE_PLACED
        case 10009:      // TRADE_RETCODE_DONE_PARTIAL
        case 10010:      // TRADE_RETCODE_ERROR_NO_ERROR
            return true;

        // Requote - can retry
        case 10004:      // TRADE_RETCODE_REQUOTE
            Print("Requote - new Bid: ", result.bid, " Ask: ", result.ask);
            return false;

        // Insufficient funds
        case 10019:      // TRADE_RETCODE_NO_MONEY
            Print("Insufficient funds");
            return false;

        // Autotrading disabled
        case 10026:      // TRADE_RETCODE_AUTOTRADE_DISABLE
        case 10027:      // TRADE_RETCODE_AUTOTRADE_DISABLED_BY_CLIENT
            Print("Autotrading is disabled");
            return false;

        // Market closed
        case 10018:      // TRADE_RETCODE_MARKET_CLOSED
            Print("Market is closed");
            return false;

        // Connection issues
        case 10012:      // TRADE_RETCODE_TIMEOUT
        case 10029:      // TRADE_RETCODE_CONNECTION_LOST
            Print("Connection problem");
            return false;

        // Generic error
        default:
            Print("Trade error: ", result.retcode, " - ", result.comment);
            return false;
    }
}
```

---

## Position Properties

### ENUM_POSITION_PROPERTY

Properties of open positions.

#### Integer Properties

| Property | Type | Description |
|----------|------|-------------|
| `POSITION_TICKET` | long | Unique position ticket |
| `POSITION_TIME` | datetime | Position opening time |
| `POSITION_TIME_MSC` | long | Position opening time in milliseconds |
| `POSITION_TIME_UPDATE` | datetime | Position modification time |
| `POSITION_TIME_UPDATE_MSC` | long | Position modification time in milliseconds |
| `POSITION_MAGIC` | long | Magic number (EA identifier) |
| `POSITION_IDENTIFIER` | long | Position identifier (unique within session) |
| `POSITION_ENTRY_TYPE` | ENUM_DEAL_TYPE | Deal type that led to position opening |
| `POSITION_VOLUME_CURRENT` | double | Current position volume |
| `POSITION_PRICE_OPEN` | double | Position open price |
| `POSITION_SL` | double | Stop Loss level |
| `POSITION_TP` | double | Take Profit level |
| `POSITION_PRICE_CURRENT` | double | Current price |
| `POSITION_SWAP` | double | Accumulated swap |
| `POSITION_PROFIT` | double | Current profit |

#### String Properties

| Property | Type | Description |
|----------|------|-------------|
| `POSITION_SYMBOL` | string | Symbol name |
| `POSITION_COMMENT` | string | Position comment |
| `POSITION_EXTERNAL_ID` | string | External identifier |

### Accessing Position Properties

```mql5
void AnalyzePositions()
{
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionSelectByTicket(PositionGetTicket(i)))
        {
            ulong ticket = PositionGetInteger(POSITION_TICKET);
            string symbol = PositionGetString(POSITION_SYMBOL);
            double volume = PositionGetDouble(POSITION_VOLUME_CURRENT);
            double profit = PositionGetDouble(POSITION_PROFIT);
            long magic = PositionGetInteger(POSITION_MAGIC);

            PrintFormat("Position %I64u %s Volume=%.2f Profit=%.2f Magic=%d",
                       ticket, symbol, volume, profit, magic);
        }
    }
}
```

---

## Order Properties

### ENUM_ORDER_PROPERTY

Properties of orders (both pending and executed).

#### Integer Properties

| Property | Type | Description |
|----------|------|-------------|
| `ORDER_TICKET` | long | Unique order ticket |
| `ORDER_TIME_SETUP` | datetime | Order setup time |
| `ORDER_TIME_SETUP_MSC` | long | Order setup time in milliseconds |
| `ORDER_TIME_DONE` | datetime | Order execution/cancellation time |
| `ORDER_TIME_DONE_MSC` | long | Order execution/cancellation time in milliseconds |
| `ORDER_TYPE` | ENUM_ORDER_TYPE | Order type |
| `ORDER_STATE` | ENUM_ORDER_STATE | Order state |
| `ORDER_TYPE_FILLING` | ENUM_ORDER_TYPE_FILLING | Filling type |
| `ORDER_TYPE_TIME` | ENUM_ORDER_TYPE_TIME | Expiration type |
| `ORDER_MAGIC` | long | Magic number |
| `ORDER_POSITION_ID` | long | Position identifier |
| `ORDER_POSITION_BY_ID` | long | Opposite position identifier |
| `ORDER_VOLUME_INITIAL` | double | Initial order volume |
| `ORDER_VOLUME_CURRENT` | double | Current order volume |
| `ORDER_PRICE_OPEN` | double | Open price |
| `ORDER_SL` | double | Stop Loss |
| `ORDER_TP` | double | Take Profit |
| `ORDER_PRICE_STOPLIMIT` | double | StopLimit price |
| `ORDER_EXPIRATION` | datetime | Order expiration time |

#### String Properties

| Property | Type | Description |
|----------|------|-------------|
| `ORDER_SYMBOL` | string | Symbol name |
| `ORDER_COMMENT` | string | Order comment |
| `ORDER_EXTERNAL_ID` | string | External identifier |

### Accessing Order Properties

```mql5
void AnalyzeOrders()
{
    for(int i = 0; i < OrdersTotal(); i++)
    {
        ulong orderTicket = OrderGetTicket(i);
        if(orderTicket > 0)
        {
            string symbol = OrderGetString(ORDER_SYMBOL);
            double volume = OrderGetDouble(ORDER_VOLUME_CURRENT);
            double price = OrderGetDouble(ORDER_PRICE_OPEN);
            ENUM_ORDER_TYPE type = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);

            PrintFormat("Order %I64u %s Type=%d Volume=%.2f Price=%.5f",
                       orderTicket, symbol, type, volume, price);
        }
    }
}
```

---

## Deal Properties

### ENUM_DEAL_PROPERTY

Properties of executed deals (completed trades).

#### Integer Properties

| Property | Type | Description |
|----------|------|-------------|
| `DEAL_TICKET` | long | Unique deal ticket |
| `ORDER_TIME` | datetime | Deal execution time |
| `ORDER_TIME_MSC` | long | Deal execution time in milliseconds |
| `ORDER_TYPE` | ENUM_DEAL_TYPE | Deal type |
| `ORDER_DIRECTION` | ENUM_DEAL_DIRECTION | Deal direction |
| `ORDER_MAGIC` | long | Magic number |
| `ORDER_POSITION_ID` | long | Position identifier |
| `ORDER_REASON` | ENUM_DEAL_REASON | Deal reason |
| `ORDER_VOLUME` | double | Deal volume |
| `ORDER_PRICE` | double | Deal price |
| `ORDER_COMMISSION` | double | Commission |
| `ORDER_SWAP` | double | Swap |
| `ORDER_PROFIT` | double | Profit |

#### String Properties

| Property | Type | Description |
|----------|------|-------------|
| `ORDER_SYMBOL` | string | Symbol name |
| `ORDER_COMMENT` | string | Deal comment |
| `ORDER_EXTERNAL_ID` | string | External identifier |

### Accessing Deal Properties

```mql5
void AnalyzeDeals()
{
    ulong dealTicket;
    int totalDeals = HistoryDealsTotal();

    for(int i = totalDeals - 1; i >= 0; i--)
    {
        if((dealTicket = HistoryDealGetTicket(i)) > 0)
        {
            string symbol = HistoryDealGetString(dealTicket, DEAL_SYMBOL);
            double volume = HistoryDealGetDouble(dealTicket, DEAL_VOLUME);
            double profit = HistoryDealGetDouble(dealTicket, DEAL_PROFIT);
            datetime time = (datetime)HistoryDealGetInteger(dealTicket, DEAL_TIME);

            PrintFormat("Deal %I64u %s Time=%s Volume=%.2f Profit=%.2f",
                       dealTicket, symbol, TimeToString(time), volume, profit);
        }
    }
}
```

---

## Practical Examples

### Check Symbol Trading Permissions

```mql5
bool CanTradeSymbol(const string symbol)
{
    // Check if symbol is visible
    if(!SymbolInfoInteger(symbol, SYMBOL_VISIBLE))
        return false;

    // Check if trading is allowed
    long tradeMode = SymbolInfoInteger(symbol, SYMBOL_TRADE_MODE);
    if(tradeMode == SYMBOL_TRADE_MODE_DISABLED)
        return false;

    return true;
}
```

### Validate Order Price

```mql5
bool IsPriceValid(const string symbol, double price, ENUM_ORDER_TYPE orderType)
{
    double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
    double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
    long stopsLevel = SymbolInfoInteger(symbol, SYMBOL_TRADE_STOPS_LEVEL);

    // Convert stopsLevel to price
    double minDistance = stopsLevel * SymbolInfoDouble(symbol, SYMBOL_POINT);

    switch(orderType)
    {
        case ORDER_TYPE_BUY_LIMIT:
            // Buy Limit must be below current bid - stopsLevel
            return price < (bid - minDistance);

        case ORDER_TYPE_SELL_LIMIT:
            // Sell Limit must be above current ask + stopsLevel
            return price > (ask + minDistance);

        case ORDER_TYPE_BUY_STOP:
            // Buy Stop must be above current ask + stopsLevel
            return price > (ask + minDistance);

        case ORDER_TYPE_SELL_STOP:
            // Sell Stop must be below current bid - stopsLevel
            return price < (bid - minDistance);

        default:
            return true;
    }
}
```

### Normalize Order Volume

```mql5
double NormalizeVolume(const string symbol, double volume)
{
    double minLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
    double lotStep = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
    double lotStepDigits = (int)MathCeil(-MathLog10(lotStep));

    // Ensure within limits
    volume = MathMax(volume, minLot);
    volume = MathMin(volume, maxLot);

    // Round to step
    volume = MathFloor(volume / lotStep) * lotStep;
    volume = NormalizeDouble(volume, lotStepDigits);

    return volume;
}
```

---

## Best Practices

### 1. Always Check Supported Filling Modes

```mql5
long fillingMode = SymbolInfoInteger(symbol, SYMBOL_FILLING_MODE);

if((fillingMode & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK)
{
    // FOK is supported
    request.type_filling = ORDER_FILLING_FOK;
}
else if((fillingMode & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC)
{
    // IOC is supported
    request.type_filling = ORDER_FILLING_IOC;
}
```

### 2. Validate Order Parameters

```mql5
bool ValidateOrder(const MqlTradeRequest &request)
{
    // Check volume
    double minLot = SymbolInfoDouble(request.symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(request.symbol, SYMBOL_VOLUME_MAX);

    if(request.volume < minLot || request.volume > maxLot)
    {
        Print("Invalid volume");
        return false;
    }

    // Check price
    if(!IsPriceValid(request.symbol, request.price, request.type))
    {
        Print("Invalid price");
        return false;
    }

    return true;
}
```

### 3. Handle Return Codes Appropriately

```mql5
if(trade.Buy(volume, symbol))
{
    Print("Order placed successfully");
}
else
{
    uint retcode = trade.ResultRetcode();

    // Handle specific errors
    if(retcode == 10019)  // No money
    {
        Print("Insufficient funds");
    }
    else if(retcode == 10004)  // Requote
    {
        Print("Requote - retry with new prices");
    }
}
```

---

## See Also

- [Trade Functions](./trade.md)
- [Account Information](./account_information.md)
- [Order Functions](./order_functions.md)
