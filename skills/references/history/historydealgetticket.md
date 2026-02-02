# HistoryDealGetTicket

Returns the deal ticket for the specified index in the list of historical deals.

## Function Signature

```mql5
ulong HistoryDealGetTicket(
    int index  // Index in the list of deals
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `index` | `int` | Index in the list of historical deals (0 to `HistoryDealsTotal()-1`) |

## Return Value

Returns the deal ticket number if successful, which also selects the deal for further operations using `HistoryDealGetDouble()`, `HistoryDealGetInteger()`, and `HistoryDealGetString()`.

Returns 0 if:
- The index is out of range
- History is not selected (call `HistorySelect()` first)
- No deals exist in the selected period

## Description

The `HistoryDealGetTicket()` function serves two purposes:
1. Returns the unique ticket number of the deal at the specified index
2. Selects that deal internally, allowing you to retrieve its properties using other history functions

## Examples

### Example 1: Iterate Through All Deals

```mql5
void OnStart()
{
    // Select history for the current symbol
    if(!HistorySelect(0, TimeCurrent()))
    {
        Print("Failed to select history");
        return;
    }

    int total_deals = HistoryDealsTotal();
    Print("Total deals in history: ", total_deals);

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            // Deal is now selected - get its properties
            datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
            string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);

            PrintFormat("Deal #%d: %s [%s] Profit=%.2f",
                       ticket, TimeToString(deal_time), symbol, profit);
        }
    }
}
```

### Example 2: Get Last N Deals

```mql5
void GetLastDeals(int count)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();
    int start_index = MathMax(0, total_deals - count);

    PrintFormat("Last %d deals:", count);

    for(int i = start_index; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
            double volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            string type_str = (deal_type == DEAL_TYPE_BUY) ? "BUY" : "SELL";

            PrintFormat("  Deal #%d: %s %s %.2f lots (Profit: %.2f)",
                       ticket, TimeToString(deal_time), type_str, volume, profit);
        }
    }
}
```

### Example 3: Find Deal by Ticket Number

```mql5
ulong FindDealByTicket(ulong search_ticket)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket == search_ticket)
        {
            Print("Found deal #", ticket);

            // Deal is now selected - get its info
            datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            PrintFormat("  Time: %s", TimeToString(deal_time));
            PrintFormat("  Symbol: %s", symbol);
            PrintFormat("  Profit: %.2f", profit);

            return ticket;
        }
    }

    Print("Deal #", search_ticket, " not found");
    return 0;
}
```

### Example 4: Calculate Win Rate

```mql5
void CalculateWinRate(datetime start_date, datetime end_date)
{
    if(!HistorySelect(start_date, end_date))
    {
        Print("Failed to select history");
        return;
    }

    int total_deals = HistoryDealsTotal();
    int winning_deals = 0;
    int losing_deals = 0;
    double total_profit = 0;
    double total_loss = 0;

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
            long deal_entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);

            // Skip balance operations
            if(deal_type == DEAL_TYPE_BALANCE || deal_type == DEAL_TYPE_CREDIT)
                continue;

            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            if(profit > 0)
            {
                winning_deals++;
                total_profit += profit;
            }
            else if(profit < 0)
            {
                losing_deals++;
                total_loss += profit;
            }
        }
    }

    int total_trades = winning_deals + losing_deals;
    double win_rate = (total_trades > 0) ? (double)winning_deals / total_trades * 100 : 0;

    Print("Trading Statistics:");
    PrintFormat("  Total Trades: %d", total_trades);
    PrintFormat("  Winning Trades: %d", winning_deals);
    PrintFormat("  Losing Trades: %d", losing_deals);
    PrintFormat("  Win Rate: %.2f%%", win_rate);
    PrintFormat("  Total Profit: %.2f", total_profit);
    PrintFormat("  Total Loss: %.2f", total_loss);
    PrintFormat("  Net Profit: %.2f", total_profit + total_loss);
}
```

### Example 5: Get Deals by Position ID

```mql5
void GetDealsByPositionID(long position_id)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    PrintFormat("Deals for Position ID=%d:", position_id);

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            long pos_id = HistoryDealGetInteger(ticket, DEAL_POSITION_ID);

            if(pos_id == position_id)
            {
                datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
                long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
                long deal_entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);
                double volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);
                double price = HistoryDealGetDouble(ticket, DEAL_PRICE);

                string type_str = (deal_type == DEAL_TYPE_BUY) ? "BUY" : "SELL";
                string entry_str = "";
                switch(deal_entry)
                {
                    case DEAL_ENTRY_IN: entry_str = "IN"; break;
                    case DEAL_ENTRY_OUT: entry_str = "OUT"; break;
                    case DEAL_ENTRY_OUT_BY: entry_str = "OUT BY"; break;
                }

                PrintFormat("  %s: Deal #%d %s %.2f @ %.5f",
                           TimeToString(deal_time), ticket, type_str, volume, price);
                PrintFormat("    Entry: %s", entry_str);
            }
        }
    }
}
```

### Example 6: Reverse Iteration (Newest First)

```mql5
void GetDealsNewestFirst(int count)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    PrintFormat("Last %d deals (newest first):", count);

    // Iterate in reverse order (newest deals first)
    for(int i = total_deals - 1; i >= MathMax(0, total_deals - count); i--)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
            string comment = HistoryDealGetString(ticket, DEAL_COMMENT);

            PrintFormat("  Deal #%d: %s [%s] Profit=%.2f Comment='%s'",
                       ticket, TimeToString(deal_time), symbol, profit, comment);
        }
    }
}
```

## Notes

1. **History Selection**: Always call `HistorySelect()` before using `HistoryDealGetTicket()` to ensure the history list is populated.

2. **Deal Selection**: When you call `HistoryDealGetTicket()`, it automatically selects that deal. You can then immediately call other property functions without needing to call `HistoryDealSelect()`.

3. **Index Range**: Valid index range is from 0 to `HistoryDealsTotal() - 1`. Accessing an index outside this range returns 0.

4. **Ordering**: Deals are typically ordered from oldest to newest (index 0 is the oldest deal in the selected period).

5. **Return Value Check**: Always check the return value (should be > 0) before using the deal ticket.

6. **Performance**: For large histories, consider filtering by date range or using more specific queries rather than iterating through all deals.

## Related Functions

- [HistoryDealSelect](historydealselect.md) - Select a deal by ticket
- [HistoryDealGetInteger](historydealgetinteger.md) - Get integer deal properties
- [HistoryDealGetDouble](historydealgetdouble.md) - Get double deal properties
- [HistoryDealGetString](historydealgetstring.md) - Get string deal properties
- [HistoryDealsTotal](historydeals_total.md) - Get total number of deals
- [HistorySelect](historyselect.md) - Select history by date range
- [HistoryOrderGetTicket](historyordergetticket.md) - Get order ticket by index

## See Also

- [Deal Properties](../trading_constants.md) - Complete list of deal property enumerations
- [Working with Trade History](historyselect.md) - Guide to accessing historical data
