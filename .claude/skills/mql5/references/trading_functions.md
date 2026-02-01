---
title: Trade Functions
source: https://www.mql5.com/en/docs/trading
fetched: 2025-02-01
---

# Trade Functions

**Source:** [https://www.mql5.com/en/docs/trading](https://www.mql5.com/en/docs/trading)

**Fetched:** 2025-02-01

---

## Table of Contents

- [Overview](#overview)
- [Basic Trading Concepts](#basic-trading-concepts)
- [Important Notes](#important-notes)
- [Trade Functions Reference](#trade-functions-reference)
- [Related Topics](#related-topics)

---

## Overview

This is the group of functions intended for managing trading activities.

## Basic Trading Concepts

Before you proceed to study the trade functions of the platform, you must have a clear understanding of the basic terms: order, deal and position:

- An **order** is an instruction given to a broker to buy or sell a financial instrument. There are two main types of orders: Market and Pending. In addition, there are special Take Profit and Stop Loss levels.
- A **deal** is the commercial exchange (buying or selling) of a financial security. Buying is executed at the demand price (Ask), and Sell is performed at the supply price (Bid). A deal can be opened as a result of market order execution or pending order triggering. Note that in some cases, execution of an order can result in several deals.
- A **position** is a trade obligation, i.e. the number of bought or sold contracts of a financial instrument. A long position is financial security bought expecting the security price go higher. A short position is an obligation to supply a security expecting the price will fall in future.

## Important Notes

- Trading functions can be used in Expert Advisors and scripts.
- Trading functions can be called only if in the properties of the Expert Advisor or script the "Allow live trading" checkbox is enabled.
- Trading can be allowed or prohibited depending on various factors described in the [Trade Permission](https://www.mql5.com/en/docs/runtime/tradepermission) section.

## Trade Functions Reference

| Function | Action |
| --- | --- |
| [OrderCalcMargin](https://www.mql5.com/en/docs/trading/ordercalcmargin) | Calculates the margin required for the specified order type, in the deposit currency |
| [OrderCalcProfit](https://www.mql5.com/en/docs/trading/ordercalcprofit) | Calculates the profit based on the parameters passed, in the deposit currency |
| [OrderCheck](https://www.mql5.com/en/docs/trading/ordercheck) | Checks if there are enough funds to execute the required trade operation |
| [OrderSend](https://www.mql5.com/en/docs/trading/ordersend) | Sends trade requests to a server |
| [OrderSendAsync](https://www.mql5.com/en/docs/trading/ordersendasync) | Asynchronously sends trade requests without waiting for the trade response of the trade server |
| [PositionsTotal](https://www.mql5.com/en/docs/trading/positionstotal) | Returns the number of open positions |
| [PositionGetSymbol](https://www.mql5.com/en/docs/trading/positiongetsymbol) | Returns the symbol corresponding to the open position |
| [PositionSelect](https://www.mql5.com/en/docs/trading/positionselect) | Chooses an open position for further working with it |
| [PositionSelectByTicket](https://www.mql5.com/en/docs/trading/positionselectbyticket) | Selects a position to work with by the ticket number specified in it |
| [PositionGetDouble](https://www.mql5.com/en/docs/trading/positiongetdouble) | Returns the requested property of an open position (double) |
| [PositionGetInteger](https://www.mql5.com/en/docs/trading/positiongetinteger) | Returns the requested property of an open position (datetime or int) |
| [PositionGetString](https://www.mql5.com/en/docs/trading/positiongetstring) | Returns the requested property of an open position (string) |
| [PositionGetTicket](https://www.mql5.com/en/docs/trading/positiongetticket) | Returns the ticket of the position with the specified index in the list of open positions |
| [OrdersTotal](https://www.mql5.com/en/docs/trading/orderstotal) | Returns the number of orders |
| [OrderGetTicket](https://www.mql5.com/en/docs/trading/ordergetticket) | Return the ticket of a corresponding order |
| [OrderSelect](https://www.mql5.com/en/docs/trading/orderselect) | Selects a order for further working with it |
| [OrderGetDouble](https://www.mql5.com/en/docs/trading/ordergetdouble) | Returns the requested property of the order (double) |
| [OrderGetInteger](https://www.mql5.com/en/docs/trading/ordergetinteger) | Returns the requested property of the order (datetime or int) |
| [OrderGetString](https://www.mql5.com/en/docs/trading/ordergetstring) | Returns the requested property of the order (string) |
| [HistorySelect](https://www.mql5.com/en/docs/trading/historyselect) | Retrieves the history of transactions and orders for the specified period of the server time |
| [HistorySelectByPosition](https://www.mql5.com/en/docs/trading/historyselectbyposition) | Requests the history of deals with a specified position identifier |
| [HistoryOrderSelect](https://www.mql5.com/en/docs/trading/historyorderselect) | Selects an order in the history for further working with it |
| [HistoryOrdersTotal](https://www.mql5.com/en/docs/trading/historyorderstotal) | Returns the number of orders in the history |
| [HistoryOrderGetTicket](https://www.mql5.com/en/docs/trading/historyordergetticket) | Return order ticket of a corresponding order in the history |
| [HistoryOrderGetDouble](https://www.mql5.com/en/docs/trading/historyordergetdouble) | Returns the requested property of an order in the history (double) |
| [HistoryOrderGetInteger](https://www.mql5.com/en/docs/trading/historyordergetinteger) | Returns the requested property of an order in the history (datetime or int) |
| [HistoryOrderGetString](https://www.mql5.com/en/docs/trading/historyordergetstring) | Returns the requested property of an order in the history (string) |
| [HistoryDealSelect](https://www.mql5.com/en/docs/trading/historydealselect) | Selects a deal in the history for further calling it through appropriate functions |
| [HistoryDealsTotal](https://www.mql5.com/en/docs/trading/historydealstotal) | Returns the number of deals in the history |
| [HistoryDealGetTicket](https://www.mql5.com/en/docs/trading/historydealgetticket) | Returns a ticket of a corresponding deal in the history |
| [HistoryDealGetDouble](https://www.mql5.com/en/docs/trading/historydealgetdouble) | Returns the requested property of a deal in the history (double) |
| [HistoryDealGetInteger](https://www.mql5.com/en/docs/trading/historydealgetinteger) | Returns the requested property of a deal in the history (datetime or int) |
| [HistoryDealGetString](https://www.mql5.com/en/docs/trading/historydealgetstring) | Returns the requested property of a deal in the history (string) |

---

## Related Topics

- [Trading Overview](trading.md) - Trading operations overview
- [Trade Classes](trade.md) - Standard Library trading classes
- [Trade Actions](trade_actions.md) - Detailed trade action types
- [Trading Constants](trading_constants.md) - Trading-related constants and enumerations
- [Order Functions](order_functions.md) - Order-specific functions
- [Market Information](market_info.md) - Symbol properties and market data
- [Account Information](account_info.md) - Account data and properties

**General information about trading operations** is available in the [client terminal help](https://www.metatrader5.com/en/terminal/help/trading/general_concept).

---

**Official Documentation:** [MQL5 Trade Functions](https://www.mql5.com/en/docs/trading)
