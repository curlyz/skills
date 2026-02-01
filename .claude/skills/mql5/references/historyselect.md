---
title: HistorySelect
source: https://www.mql5.com/en/docs/trading/historyselect
fetched: 2025-02-01
---

# HistorySelect

## Table of Contents

- [Function Overview](#function-overview)
- [Syntax](#syntax)
- [Parameters](#parameters)
- [Return Value](#return-value)
- [Usage Patterns](#usage-patterns)
  - [Basic Date Range Selection](#basic-date-range-selection)
  - [Selecting Today's History](#selecting-todays-history)
  - [Selecting Last N Days](#selecting-last-n-days)
  - [Filtering by Symbol](#filtering-by-symbol)
  - [Performance Best Practices](#performance-best-practices)
- [Error Handling](#error-handling)
- [Common Use Cases](#common-use-cases)
- [Cross-References](#cross-references)

## Function Overview

Retrieves the history of deals and orders for the specified period of server time. This is the primary function for accessing historical trading data in MQL5.

**Key Concepts:**
- Creates both orders and deals lists in memory for fast access
- Required before using any history retrieval functions
- Date range is inclusive (includes both from_date and to_date)

## Syntax

```mql5
bool HistorySelect(
   datetime from_date,  // From date
   datetime to_date     // To date
);
```

## Parameters

**from_date**
- [in] Start date of the request
- Use `0` to select from the beginning of account history
- Server time (not local time)

**to_date**
- [in] End date of the request
- Use `TimeCurrent()` for current moment
- Server time (not local time)

## Return Value

Returns `true` if successful, otherwise `false`. To get error information, call `GetLastError()`.

## Usage Patterns

### Basic Date Range Selection

```mql5
// Select entire history
if(!HistorySelect(0, TimeCurrent()))
{
    Print("HistorySelect failed. Error: ", GetLastError());
    return;
}

// Select last 30 days
datetime to = TimeCurrent();
datetime from = to - PeriodSeconds(PERIOD_D1) * 30;
if(!HistorySelect(from, to))
{
    Print("Failed to select last 30 days. Error: ", GetLastError());
}
```

### Selecting Today's History

```mql5
// Select only today's history
MqlDateTime dt;
TimeCurrent(dt);
datetime today_start = StringToTime(StringFormat("%04d.%02d.%02d 00:00:00",
                                                  dt.year, dt.mon, dt.day));

if(!HistorySelect(today_start, TimeCurrent()))
{
    Print("Failed to select today's history");
}
```

### Selecting Last N Days

```mql5
// Helper function to select last N days
bool SelectHistoryDays(int days)
{
    datetime to = TimeCurrent();
    datetime from = to - PeriodSeconds(PERIOD_D1) * days;
    ResetLastError();

    if(!HistorySelect(from, to))
    {
        PrintFormat("HistorySelect(%s, %s) failed. Error %d",
                    TimeToString(from), TimeToString(to), GetLastError());
        return false;
    }
    return true;
}

// Usage
if(SelectHistoryDays(7))
{
    Print("Selected last 7 days. Orders: ", HistoryOrdersTotal(),
          " Deals: ", HistoryDealsTotal());
}
```

### Filtering by Symbol

After selecting history, filter results by symbol:

```mql5
void PrintSymbolHistory(string symbol_filter)
{
    if(!HistorySelect(0, TimeCurrent()))
        return;

    int total_deals = HistoryDealsTotal();
    int symbol_deals = 0;

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(ticket == 0) continue;

        string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
        if(symbol == symbol_filter)
        {
            symbol_deals++;
            // Process deal
        }
    }

    PrintFormat("Symbol %s: %d deals out of %d total",
                symbol_filter, symbol_deals, total_deals);
}
```

### Performance Best Practices

**1. Minimize History Selections**

```mql5
// BAD: Selecting history multiple times
void ProcessDealsBad()
{
    for(int i = 0; i < HistoryDealsTotal(); i++)
    {
        HistorySelect(0, TimeCurrent());  // Don't do this!
        ulong ticket = HistoryDealGetTicket(i);
        // ...
    }
}

// GOOD: Select once, iterate many times
void ProcessDealsGood()
{
    if(!HistorySelect(0, TimeCurrent()))
        return;

    for(int i = 0; i < HistoryDealsTotal(); i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        // ...
    }
}
```

**2. Use Smaller Date Ranges for Performance**

```mql5
// For real-time analysis, only select recent history
datetime SelectOptimalRange()
{
    // For high-frequency trading, select last 1 hour
    return TimeCurrent() - PeriodSeconds(PERIOD_H1);

    // For daily analysis, select last 24 hours
    // return TimeCurrent() - PeriodSeconds(PERIOD_D1);
}
```

**3. Cache Results When Possible**

```mql5
class HistoryCache
{
private:
    datetime last_from, last_to;
    bool is_cached;

public:
    HistoryCache() : last_from(0), last_to(0), is_cached(false) {}

    bool EnsureHistory(datetime from, datetime to)
    {
        if(is_cached && from == last_from && to == last_to)
            return true;  // Already selected

        is_cached = HistorySelect(from, to);
        if(is_cached)
        {
            last_from = from;
            last_to = to;
        }
        return is_cached;
    }
};
```

## Error Handling

Always check return values and handle errors:

```mql5
bool SafeHistorySelect(datetime from, datetime to)
{
    ResetLastError();

    if(!HistorySelect(from, to))
    {
        int error = GetLastError();
        switch(error)
        {
            case 0:
                Print("HistorySelect: No data in specified range");
                break;
            default:
                PrintFormat("HistorySelect failed with error %d", error);
        }
        return false;
    }

    // Verify we got data
    if(HistoryOrdersTotal() == 0 && HistoryDealsTotal() == 0)
    {
        Print("Warning: No orders or deals in selected range");
    }

    return true;
}
```

## Common Use Cases

**1. Calculate Daily Profit/Loss**

```mql5
double CalculateDailyProfit()
{
    MqlDateTime dt;
    TimeCurrent(dt);
    datetime start = StringToTime(StringFormat("%04d.%02d.%02d 00:00:00",
                                                  dt.year, dt.mon, dt.day));

    if(!HistorySelect(start, TimeCurrent()))
        return 0;

    double total_profit = 0;
    int total = HistoryDealsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(ticket > 0)
        {
            total_profit += HistoryDealGetDouble(ticket, DEAL_PROFIT);
        }
    }

    return total_profit;
}
```

**2. Find All Closed Positions**

```mql5
void ListClosedPositions()
{
    if(!HistorySelect(0, TimeCurrent()))
        return;

    int total = HistoryDealsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(ticket == 0) continue;

        long entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);

        // Only look at closing deals
        if(entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_OUT_BY)
        {
            long pos_id = HistoryDealGetInteger(ticket, DEAL_POSITION_ID);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            PrintFormat("Position #%d closed. Profit: %.2f", pos_id, profit);
        }
    }
}
```

## Note

HistorySelect() creates a list of orders and a list of trades in a mql5-program, for further referring to the list elements using corresponding functions. The deals list size can be returned using the `HistoryDealsTotal()` function; the size of the list of orders in the history can be obtained using `HistoryOrdersTotal()`. Selection in the list of orders should be better performed by `HistoryOrderGetTicket()`, for items in the list of deals `HistoryDealGetTicket()` suits better.

After using `HistoryOrderSelect()`, the list of history orders available to the mql5 program is reset and filled again by the found order, if the search of an order by the ticket has been completed successfully. The same applies to the list of deals available to the mql5 program - it is reset by `HistoryDealSelect()` and filled again in case of a successful receipt of a deal by ticket number.

## Example

```mql5
void OnStart()
{
    color BuyColor = clrBlue;
    color SellColor = clrRed;

    //--- request trade history
    HistorySelect(0, TimeCurrent());

    //--- create objects
    string name;
    uint total = HistoryDealsTotal();
    ulong ticket = 0;
    double price;
    double profit;
    datetime time;
    string symbol;
    long type;
    long entry;

    //--- for all deals
    for(uint i = 0; i < total; i++)
    {
        //--- try to get deals ticket
        if((ticket = HistoryDealGetTicket(i)) > 0)
        {
            //--- get deals properties
            price = HistoryDealGetDouble(ticket, DEAL_PRICE);
            time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
            type = HistoryDealGetInteger(ticket, DEAL_TYPE);
            entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);
            profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            //--- only for current symbol
            if(price && time && symbol == Symbol())
            {
                //--- create price object
                name = "TradeHistory_Deal_" + string(ticket);
                if(entry)
                    ObjectCreate(0, name, OBJ_ARROW_RIGHT_PRICE, 0, time, price, 0, 0);
                else
                    ObjectCreate(0, name, OBJ_ARROW_LEFT_PRICE, 0, time, price, 0, 0);

                //--- set object properties
                ObjectSetInteger(0, name, OBJPROP_SELECTABLE, 0);
                ObjectSetInteger(0, name, OBJPROP_BACK, 0);
                ObjectSetInteger(0, name, OBJPROP_COLOR, type ? BuyColor : SellColor);
                if(profit != 0)
                    ObjectSetString(0, name, OBJPROP_TEXT, "Profit: " + string(profit));
            }
        }
    }

    //--- apply on chart
    ChartRedraw();
}
```

## Cross-References

### Related Functions
- [HistorySelectByPosition](/en/docs/trading/historyselectbyposition) - Select history by position ID
- [HistoryOrderSelect](/en/docs/trading/historyorderselect) - Select specific order by ticket
- [HistoryDealSelect](/en/docs/trading/historydealselect) - Select specific deal by ticket
- [HistoryOrdersTotal](/en/docs/trading/historyorderstotal) - Get total orders in selection
- [HistoryDealsTotal](/en/docs/trading/historydealstotal) - Get total deals in selection

### Property Access Functions
- [HistoryOrderGetTicket](/en/docs/trading/historyordergetticket) - Get order ticket by index
- [HistoryDealGetTicket](/en/docs/trading/historydealgetticket) - Get deal ticket by index
- [HistoryOrderGetDouble](/en/docs/trading/historyordergetdouble) - Get order double property
- [HistoryOrderGetInteger](/en/docs/trading/historyordergetinteger) - Get order integer property
- [HistoryOrderGetString](/en/docs/trading/historyordergetstring) - Get order string property
- [HistoryDealGetDouble](/en/docs/trading/historydealgetdouble) - Get deal double property
- [HistoryDealGetInteger](/en/docs/trading/historydealgetinteger) - Get deal integer property
- [HistoryDealGetString](/en/docs/trading/historydealgetstring) - Get deal string property

### Position Functions
- [PositionSelect](/en/docs/trading/positionselect) - Select current position
- [PositionGetInteger](/en/docs/trading/positiongetinteger) - Get position property
