# Trade Functions

**Source:** https://www.mql5.com/en/docs/trading

This is the group of functions intended for managing trading activities.

## Understanding Trading Concepts

Before you proceed to study the trade functions of the platform, you must have a clear understanding of the basic terms: order, deal and position:

- **Order**: An instruction given to a broker to buy or sell a financial instrument. There are two main types of orders: Market and Pending. In addition, there are special Take Profit and Stop Loss levels.

- **Deal**: The commercial exchange (buying or selling) of a financial security. Buying is executed at the demand price (Ask), and Sell is performed at the supply price (Bid). A deal can be opened as a result of market order execution or pending order triggering. Note that in some cases, execution of an order can result in several deals.

- **Position**: A trade obligation, i.e. the number of bought or sold contracts of a financial instrument. A long position is financial security bought expecting the security price go higher. A short position is an obligation to supply a security expecting the price will fall in future.

General information about trading operations is available in the client terminal help.

## Usage Notes

- Trading functions can be used in Expert Advisors and scripts
- Trading functions can be called only if in the properties of the Expert Advisor or script the "Allow live trading" checkbox is enabled
- Trading can be allowed or prohibited depending on various factors described in the Trade Permission section

## Function Reference

### OrderCalcMargin

Calculates the margin required for the specified order type, in the deposit currency.

```mql5
bool OrderCalcMargin(
   ENUM_ORDER_TYPE       action,      // order type
   const string          symbol,      // symbol
   double                volume,      // volume
   double                price,       // price
   double&               margin       // resulting margin value
   );
```

### OrderCalcProfit

Calculates the profit based on the parameters passed, in the deposit currency.

```mql5
bool OrderCalcProfit(
   ENUM_ORDER_TYPE       action,      // order type
   const string          symbol,      // symbol
   double                volume,      // volume
   double                price_open,  // open price
   double                price_close, // close price
   double&               profit       // resulting profit value
   );
```

### OrderCheck

Checks if there are enough funds to execute the required trade operation.

```mql5
bool OrderCheck(
   const MqlTradeRequest& request,    // request structure
   MqlTradeCheckResult&  result       // result structure
   );
```

### OrderSend

Sends trade requests to a server.

```mql5
bool OrderSend(
   const MqlTradeRequest& request,    // request structure
   MqlTradeResult&       result       // result structure
   );
```

### OrderSendAsync

Asynchronously sends trade requests without waiting for the trade response of the trade server.

```mql5
bool OrderSendAsync(
   const MqlTradeRequest& request,    // request structure
   MqlTradeResult&       result       // result structure
   );
```

### PositionsTotal

Returns the number of open positions.

```mql5
int PositionsTotal();
```

### PositionGetSymbol

Returns the symbol corresponding to the open position.

```mql5
string PositionGetSymbol(
   int  index   // position index
   );
```

### PositionSelect

Chooses an open position for further working with it.

```mql5
bool PositionSelect(
   const string  symbol   // symbol name
   );
```

### PositionSelectByTicket

Selects a position to work with by the ticket number specified in it.

```mql5
bool PositionSelectByTicket(
   ulong  ticket   // position ticket
   );
```

### PositionGetDouble

Returns the requested property of an open position (double).

```mql5
double PositionGetDouble(
   ENUM_POSITION_PROPERTY property_id   // property identifier
   );
```

### PositionGetInteger

Returns the requested property of an open position (datetime or int).

```mql5
long PositionGetInteger(
   ENUM_POSITION_PROPERTY_INTEGER  property_id   // property identifier
   );
```

### PositionGetString

Returns the requested property of an open position (string).

```mql5
string PositionGetString(
   ENUM_POSITION_PROPERTY_STRING  property_id   // property identifier
   );
```

### PositionGetTicket

Returns the ticket of the position with the specified index in the list of open positions.

```mql5
ulong PositionGetTicket(
   int  index   // position index
   );
```

### OrdersTotal

Returns the number of orders.

```mql5
int OrdersTotal();
```

### OrderGetTicket

Return the ticket of a corresponding order.

```mql5
ulong OrderGetTicket(
   int  index   // order index
   );
```

### OrderSelect

Selects a order for further working with it.

```mql5
bool OrderSelect(
   ulong  ticket   // order ticket
   );
```

### OrderGetDouble

Returns the requested property of the order (double).

```mql5
double OrderGetDouble(
   ENUM_ORDER_PROPERTY  property_id   // property identifier
   );
```

### OrderGetInteger

Returns the requested property of the order (datetime or int).

```mql5
long OrderGetInteger(
   ENUM_ORDER_PROPERTY_INTEGER  property_id   // property identifier
   );
```

### OrderGetString

Returns the requested property of the order (string).

```mql5
string OrderGetString(
   ENUM_ORDER_PROPERTY_STRING  property_id   // property identifier
   );
```

### HistorySelect

Retrieves the history of transactions and orders for the specified period of the server time.

```mql5
bool HistorySelect(
   datetime  from_date,   // start date and time
   datetime  to_date      // end date and time
   );
```

### HistorySelectByPosition

Requests the history of deals with a specified position identifier.

```mql5
bool HistorySelectByPosition(
   ulong  position_id   // position ID
   );
```

### HistoryOrderSelect

Selects an order in the history for further working with it.

```mql5
bool HistoryOrderSelect(
   ulong  ticket_number   // order ticket
   );
```

### HistoryOrdersTotal

Returns the number of orders in the history.

```mql5
int HistoryOrdersTotal();
```

### HistoryOrderGetTicket

Return order ticket of a corresponding order in the history.

```mql5
ulong HistoryOrderGetTicket(
   int  index   // order index
   );
```

### HistoryOrderGetDouble

Returns the requested property of an order in the history (double).

```mql5
double HistoryOrderGetDouble(
   ENUM_ORDER_PROPERTY_DOUBLE  property_id   // property identifier
   );
```

### HistoryOrderGetInteger

Returns the requested property of an order in the history (datetime or int).

```mql5
long HistoryOrderGetInteger(
   ENUM_ORDER_PROPERTY_INTEGER  property_id   // property identifier
   );
```

### HistoryOrderGetString

Returns the requested property of an order in the history (string).

```mql5
string HistoryOrderGetString(
   ENUM_ORDER_PROPERTY_STRING  property_id   // property identifier
   );
```

### HistoryDealSelect

Selects a deal in the history for further calling it through appropriate functions.

```mql5
bool HistoryDealSelect(
   ulong  ticket_number   // deal ticket
   );
```

### HistoryDealsTotal

Returns the number of deals in the history.

```mql5
int HistoryDealsTotal();
```

### HistoryDealGetTicket

Returns a ticket of a corresponding deal in the history.

```mql5
ulong HistoryDealGetTicket(
   int  index   // deal index
   );
```

### HistoryDealGetDouble

Returns the requested property of a deal in the history (double).

```mql5
double HistoryDealGetDouble(
   ENUM_DEAL_PROPERTY_DOUBLE  property_id   // property identifier
   );
```

### HistoryDealGetInteger

Returns the requested property of a deal in the history (datetime or int).

```mql5
long HistoryDealGetInteger(
   ENUM_DEAL_PROPERTY_INTEGER  property_id   // property identifier
   );
```

### HistoryDealGetString

Returns the requested property of a deal in the history (string).

```mql5
string HistoryDealGetString(
   ENUM_DEAL_PROPERTY_STRING  property_id   // property identifier
   );
```

## See Also

- [MQL5 Reference - Trade Functions](https://www.mql5.com/en/docs/trading)
- [Constants, Enumerations and Structures - Trade Constants](https://www.mql5.com/en/docs/constants/tradingconstants)
