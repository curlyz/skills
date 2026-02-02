# Trading Functions Overview

MQL5 provides a comprehensive set of trading functions for executing trade operations, managing orders, positions, and accessing trading history. These functions are essential for Expert Advisors, scripts, and indicators that need to interact with the trading server.

## Categories

### 1. Order Calculation Functions
Functions for calculating margin and profit before executing trades:
- [OrderCalcMargin()](./ordercalcmargin.md) - Calculate margin required for a trade operation
- [OrderCalcProfit()](./ordercalcprofit.md) - Calculate profit for a trade operation
- [OrderCheck()](./ordercheck.md) - Verify if there are enough funds for a trade operation

### 2. Order Execution Functions
Functions for sending trade requests:
- [OrderSend()](./ordersend.md) - Send a trade request to the server synchronously
- [OrderSendAsync()](./ordersendasync.md) - Send a trade request to the server asynchronously

### 3. Current Order Functions
Functions for working with current pending orders:
- [OrdersTotal()](./orderstotal.md) - Returns the number of current pending orders
- [OrderGetTicket()](./ordergetticket.md) - Select an order by index in the list
- [OrderSelect()](./orderselect.md) - Select an order by ticket
- [OrderGetDouble()](./ordergetdouble.md) - Get double properties of an order
- [OrderGetInteger()](./ordergetinteger.md) - Get integer properties of an order
- [OrderGetString()](./ordergetstring.md) - Get string properties of an order

### 4. Position Functions
Functions for working with open positions:
- [PositionsTotal()](./positionstotal.md) - Returns the number of open positions
- [PositionGetSymbol()](./positiongetsymbol.md) - Get symbol for a position by index
- [PositionSelect()](./positionselect.md) - Select a position by symbol
- [PositionSelectByTicket()](./positionselectbyticket.md) - Select a position by ticket
- [PositionGetDouble()](./positiongetdouble.md) - Get double properties of a position
- [PositionGetInteger()](./positiongetinteger.md) - Get integer properties of a position
- [PositionGetString()](./positiongetstring.md) - Get string properties of a position
- [PositionGetTicket()](./positiongetticket.md) - Get position ticket by index

### 5. History Access Functions
Functions for accessing trading history:
- [HistorySelect()](./historyselect.md) - Select history for a specified time interval
- [HistorySelectByPosition()](./historyselectbyposition.md) - Select history by position ID

### 6. History Order Functions
Functions for accessing historical orders:
- [HistoryOrdersTotal()](./historyorderstotal.md) - Returns the number of historical orders
- [HistoryOrderGetTicket()](./historyordergetticket.md) - Get historical order ticket
- [HistoryOrderSelect()](./historyorderselect.md) - Select a historical order
- [HistoryOrderGetDouble()](./historyordergetdouble.md) - Get double properties of a historical order
- [HistoryOrderGetInteger()](./historyordergetinteger.md) - Get integer properties of a historical order
- [HistoryOrderGetString()](./historyordergetstring.md) - Get string properties of a historical order

### 7. History Deal Functions
Functions for accessing historical deals:
- [HistoryDealsTotal()](./historydeals_total.md) - Returns the number of historical deals
- [HistoryDealGetTicket()](./historydealgetticket.md) - Get historical deal ticket
- [HistoryDealSelect()](./historydealselect.md) - Select a historical deal
- [HistoryDealGetDouble()](./historydealgetdouble.md) - Get double properties of a historical deal
- [HistoryDealGetInteger()](./historydealgetinteger.md) - Get integer properties of a historical deal
- [HistoryDealGetString()](./historydealgetstring.md) - Get string properties of a historical deal

## Key Concepts

### Orders vs Positions
- **Order**: A request to conduct a transaction (pending order like Buy Limit, Sell Stop, etc.)
- **Position**: The result of one or more deals (actual market position)
- Orders are executed and result in deals, which in turn create or modify positions

### Account Types
- **Netting** (ACCOUNT_MARGIN_MODE_RETAIL_NETTING and ACCOUNT_MARGIN_MODE_EXCHANGE): Only one position per symbol
- **Hedging** (ACCOUNT_MARGIN_MODE_RETAIL_HEDGING): Multiple positions per symbol allowed

### Trade Request Structure
All trade operations use the `MqlTradeRequest` structure which contains:
- Action type (what to do)
- Symbol
- Volume
- Price
- Stop Loss/Take Profit
- Order type
- Expiration
- Magic number
- And more...

### Trade Result Structure
Results are returned in the `MqlTradeResult` structure containing:
- Return code
- Order ticket
- Deal ticket
- Volume executed
- Price
- Comment

## Common Workflow

1. **Pre-trade Check**: Use `OrderCheck()` to verify sufficient funds
2. **Calculate**: Use `OrderCalcMargin()` and `OrderCalcProfit()` for risk analysis
3. **Send Order**: Use `OrderSend()` or `OrderSendAsync()` to execute
4. **Monitor**: Use `OnTradeTransaction()` handler to track execution
5. **Analyze**: Use history functions to review past trades

## Error Handling
Always check return values and use `GetLastError()` to diagnose issues:
- Return code 0 typically means success
- Return codes 10004-10040 indicate various error conditions
- Common errors: insufficient funds, invalid price, trading disabled, market closed

## Best Practices

1. **Always validate** trade requests with `OrderCheck()` before sending
2. **Use Magic Numbers** to identify your EA's orders
3. **Check return codes** and handle errors appropriately
4. **Normalize prices** and volumes according to symbol requirements
5. **Consider slippage** by setting appropriate deviation values
6. **Use async mode** for high-frequency operations
7. **Keep detailed logs** for debugging and analysis

## See Also

- [Trade Operation Types](https://www.mql5.com/en/docs/constants/tradingconstants/orderproperties)
- [Trade Request Structure](https://www.mql5.com/en/docs/constants/structures/mqltraderequest)
- [Trade Result Structure](https://www.mql5.com/en/docs/constants/structures/mqltraderesult)
