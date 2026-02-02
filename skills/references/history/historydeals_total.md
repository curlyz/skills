# HistoryDealsTotal

Returns the number of deals in the selected history.

## Function Signature

```mql5
int HistoryDealsTotal();
```

## Parameters

None

## Return Value

Returns the total number of deals in the history selected by `HistorySelect()`. Returns 0 if:
- No history is selected
- No deals exist in the selected period
- The history selection failed

## Description

The `HistoryDealsTotal()` function returns the count of all deals in the currently selected history range. This includes all deal types:
- Buy/Sell deals (actual trades)
- Balance operations (deposits, withdrawals)
- Credit operations
- Commission charges
- Other balance adjustments

## Examples

### Example 1: Get Total Deal Count

```mql5
void OnStart()
{
    // Select history from the beginning of time until now
    if(!HistorySelect(0, TimeCurrent()))
    {
        Print("Failed to select history. Error: ", GetLastError());
        return;
    }

    int total_deals = HistoryDealsTotal();
    Print("Total deals in history: ", total_deals);
}
```

### Example 2: Count Deals by Type

```mql5
void CountDealsByType()
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    int buy_deals = 0;
    int sell_deals = 0;
    int balance_ops = 0;
    int credit_ops = 0;

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);

            switch(deal_type)
            {
                case DEAL_TYPE_BUY:
                    buy_deals++;
                    break;
                case DEAL_TYPE_SELL:
                    sell_deals++;
                    break;
                case DEAL_TYPE_BALANCE:
                    balance_ops++;
                    break;
                case DEAL_TYPE_CREDIT:
                    credit_ops++;
                    break;
            }
        }
    }

    Print("Deal Statistics:");
    PrintFormat("  Total Deals: %d", total_deals);
    PrintFormat("  Buy Deals: %d", buy_deals);
    PrintFormat("  Sell Deals: %d", sell_deals);
    PrintFormat("  Balance Operations: %d", balance_ops);
    PrintFormat("  Credit Operations: %d", credit_ops);
}
```

### Example 3: Count Deals for Specific Period

```mql5
void CountDealsInPeriod(datetime start_date, datetime end_date)
{
    if(!HistorySelect(start_date, end_date))
    {
        Print("Failed to select history. Error: ", GetLastError());
        return;
    }

    int total_deals = HistoryDealsTotal();

    PrintFormat("Deals between %s and %s:",
               TimeToString(start_date, TIME_DATE|TIME_SECONDS),
               TimeToString(end_date, TIME_DATE|TIME_SECONDS));
    PrintFormat("  Total: %d deals", total_deals);

    // Calculate total volume and profit
    double total_volume = 0;
    double total_profit = 0;

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);

            // Only count actual trades (buy/sell)
            if(deal_type == DEAL_TYPE_BUY || deal_type == DEAL_TYPE_SELL)
            {
                total_volume += HistoryDealGetDouble(ticket, DEAL_VOLUME);
                total_profit += HistoryDealGetDouble(ticket, DEAL_PROFIT);
            }
        }
    }

    PrintFormat("  Total Volume: %.2f lots", total_volume);
    PrintFormat("  Total Profit: %.2f", total_profit);
}
```

### Example 4: Get Deals by Day

```mql5
void GetDailyDealCounts()
{
    // Select history for the last 30 days
    datetime end_date = TimeCurrent();
    datetime start_date = end_date - PeriodSeconds(PERIOD_D1) * 30;

    if(!HistorySelect(start_date, end_date))
    {
        Print("Failed to select history");
        return;
    }

    int total_deals = HistoryDealsTotal();

    // Array to store daily counts
    int daily_counts[];
    datetime daily_dates[];

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            datetime deal_day = StringToTime(TimeToString(deal_time, TIME_DATE));

            // Search for existing day
            bool found = false;
            for(int j = 0; j < ArraySize(daily_dates); j++)
            {
                if(daily_dates[j] == deal_day)
                {
                    daily_counts[j]++;
                    found = true;
                    break;
                }
            }

            // Add new day if not found
            if(!found)
            {
                int size = ArraySize(daily_dates);
                ArrayResize(daily_dates, size + 1);
                ArrayResize(daily_counts, size + 1);
                daily_dates[size] = deal_day;
                daily_counts[size] = 1;
            }
        }
    }

    // Print daily statistics
    Print("Daily Deal Counts (Last 30 Days):");
    for(int i = 0; i < ArraySize(daily_dates); i++)
    {
        PrintFormat("  %s: %d deals", TimeToString(daily_dates[i], TIME_DATE), daily_counts[i]);
    }
}
```

### Example 5: Check If History Is Empty

```mql5
bool HasTradingHistory()
{
    // Select history for the current month
    MqlDateTime dt;
    TimeCurrent(dt);
    dt.day = 1;
    dt.hour = 0;
    dt.min = 0;
    dt.sec = 0;
    datetime month_start = StructToTime(dt);

    if(!HistorySelect(month_start, TimeCurrent()))
    {
        return false;
    }

    int total_deals = HistoryDealsTotal();

    if(total_deals == 0)
    {
        Print("No trading history this month");
        return false;
    }
    else
    {
        Print("Found ", total_deals, " deals this month");
        return true;
    }
}
```

### Example 6: Average Deal Size

```mql5
void CalculateAverageDealSize()
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    if(total_deals == 0)
    {
        Print("No deals in history");
        return;
    }

    double total_volume = 0;
    int trade_count = 0;

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);

            // Only count actual trades (not balance operations)
            if(deal_type == DEAL_TYPE_BUY || deal_type == DEAL_TYPE_SELL)
            {
                total_volume += HistoryDealGetDouble(ticket, DEAL_VOLUME);
                trade_count++;
            }
        }
    }

    if(trade_count > 0)
    {
        double avg_volume = total_volume / trade_count;
        Print("Trade Volume Statistics:");
        PrintFormat("  Total Trades: %d", trade_count);
        PrintFormat("  Total Volume: %.2f lots", total_volume);
        PrintFormat("  Average Deal Size: %.2f lots", avg_volume);
    }
    else
    {
        Print("No trade deals found (only balance operations)");
    }
}
```

### Example 7: Progress Indicator for Processing

```mql5
void ProcessAllDealsWithProgress()
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    if(total_deals == 0)
    {
        Print("No deals to process");
        return;
    }

    Print("Processing ", total_deals, " deals...");

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            // Process deal here...
            // (e.g., export to file, calculate statistics, etc.)

            // Show progress every 100 deals
            if((i + 1) % 100 == 0)
            {
                PrintFormat("Progress: %d/%d deals processed (%.1f%%)",
                           i + 1, total_deals, (i + 1) * 100.0 / total_deals);
            }
        }
    }

    Print("Processing complete!");
}
```

## Notes

1. **History Selection**: Always call `HistorySelect()` before calling `HistoryDealsTotal()` to specify the date range.

2. **Date Range**: The count only includes deals within the date range specified in `HistorySelect()`.

3. **Deal Types**: The count includes ALL deal types, not just buy/sell trades. Use `HistoryDealGetInteger(DEAL_TYPE)` to filter by type.

4. **Performance**: For large histories, consider narrowing the date range to improve performance.

5. **Index Range**: Valid indices for `HistoryDealGetTicket()` are 0 to `HistoryDealsTotal() - 1`.

6. **Zero Return**: A return value of 0 can mean either no deals exist OR history selection failed. Check `HistorySelect()` return value to distinguish.

## Related Functions

- [HistorySelect](historyselect.md) - Select history by date range
- [HistoryDealGetTicket](historydealgetticket.md) - Get deal ticket by index
- [HistoryDealSelect](historydealselect.md) - Select a deal by ticket
- [HistoryOrdersTotal](historyorderstotal.md) - Get total number of orders
- [HistoryOrderGetTicket](historyordergetticket.md) - Get order ticket by index

## See Also

- [Deal Properties](../trading_constants.md) - Complete list of deal property enumerations
- [Working with Trade History](historyselect.md) - Guide to accessing historical data
- [Python Integration](../python_integration.md) - Using history functions from Python
