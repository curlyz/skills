# HistoryDealGetString

Returns the value of a string property for a historical deal.

## Function Signature

```mql5
string HistoryDealGetString(
    ulong ticket_number,        // Deal ticket
    ENUM_DEAL_PROPERTY_STRING property_id  // Property identifier
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `ticket_number` | `ulong` | Deal ticket number |
| `property_id` | `ENUM_DEAL_PROPERTY_STRING` | Identifier of the deal property to retrieve |

## Return Value

Returns the value of the specified string property. If the deal is not selected or the property is invalid, returns an empty string. To get error information, call `GetLastError()`.

## Deal String Properties

| Property | Description | Type |
|----------|-------------|------|
| `DEAL_SYMBOL` | Symbol name (e.g., "EURUSD") | `string` |
| `DEAL_COMMENT` | Deal comment | `string` |
| `DEAL_EXTERNAL_ID` | Deal identifier in external system | `string` |

## Error Handling

Possible error codes:
- **4753** - Deal not selected (call `HistoryDealSelect()` first)
- **4051** - Invalid parameter (invalid property ID)

## Examples

### Example 1: Get Deal Symbol and Comment

```mql5
void OnStart()
{
    // Select history for the current symbol
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            // Get string properties
            string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
            string comment = HistoryDealGetString(ticket, DEAL_COMMENT);

            // Get other properties for context
            double volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            PrintFormat("Deal #%d [%s]: Volume=%.2f, Profit=%.2f, Comment='%s'",
                       ticket, symbol, volume, profit, comment);
        }
    }
}
```

### Example 2: Filter Deals by Symbol

```mql5
void GetDealsBySymbol(string symbol_name)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();
    int count = 0;

    PrintFormat("Searching for deals on %s...", symbol_name);

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);

            if(symbol == symbol_name)
            {
                datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
                long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
                double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
                string comment = HistoryDealGetString(ticket, DEAL_COMMENT);

                PrintFormat("  Deal #%d: %s Type=%s Profit=%.2f Comment='%s'",
                           ticket, TimeToString(deal_time),
                           (deal_type == DEAL_TYPE_BUY) ? "BUY" : "SELL",
                           profit, comment);
                count++;
            }
        }
    }

    Print("Total deals found: ", count);
}
```

### Example 3: Search Deals by Comment Pattern

```mql5
void FindDealsByComment(string search_pattern)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();
    int count = 0;

    PrintFormat("Searching for deals with comment containing '%s'...", search_pattern);

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            string comment = HistoryDealGetString(ticket, DEAL_COMMENT);

            if(StringFind(comment, search_pattern) >= 0)
            {
                string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
                double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

                PrintFormat("  Deal #%d [%s]: Profit=%.2f, Comment='%s'",
                           ticket, symbol, profit, comment);
                count++;
            }
        }
    }

    Print("Total deals found: ", count);
}
```

### Example 4: Get Deal Summary with All Properties

```mql5
void GetCompleteDealInfo(ulong deal_ticket)
{
    if(!HistoryDealSelect(deal_ticket))
    {
        Print("Failed to select deal. Error: ", GetLastError());
        return;
    }

    Print("Complete Deal Information:");

    // String properties
    string symbol = HistoryDealGetString(deal_ticket, DEAL_SYMBOL);
    string comment = HistoryDealGetString(deal_ticket, DEAL_COMMENT);
    string external_id = HistoryDealGetString(deal_ticket, DEAL_EXTERNAL_ID);

    Print("String Properties:");
    PrintFormat("  Symbol: %s", symbol);
    PrintFormat("  Comment: %s", comment);
    PrintFormat("  External ID: %s", external_id);

    // Integer properties
    long deal_type = HistoryDealGetInteger(deal_ticket, DEAL_TYPE);
    long deal_entry = HistoryDealGetInteger(deal_ticket, DEAL_ENTRY);
    datetime deal_time = (datetime)HistoryDealGetInteger(deal_ticket, DEAL_TIME);
    long magic = HistoryDealGetInteger(deal_ticket, DEAL_MAGIC);

    Print("Integer Properties:");
    PrintFormat("  Type: %d", deal_type);
    PrintFormat("  Entry: %d", deal_entry);
    PrintFormat("  Time: %s", TimeToString(deal_time));
    PrintFormat("  Magic: %d", magic);

    // Double properties
    double volume = HistoryDealGetDouble(deal_ticket, DEAL_VOLUME);
    double price = HistoryDealGetDouble(deal_ticket, DEAL_PRICE);
    double profit = HistoryDealGetDouble(deal_ticket, DEAL_PROFIT);
    double commission = HistoryDealGetDouble(deal_ticket, DEAL_COMMISSION);

    Print("Double Properties:");
    PrintFormat("  Volume: %.2f", volume);
    PrintFormat("  Price: %.5f", price);
    PrintFormat("  Profit: %.2f", profit);
    PrintFormat("  Commission: %.2f", commission);
}
```

### Example 5: Group Deals by Symbol

```mql5
void GroupDealsBySymbol()
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    // Use a simple array to track symbols
    string symbols[];
    double profits[];

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            // Search for existing symbol
            bool found = false;
            for(int j = 0; j < ArraySize(symbols); j++)
            {
                if(symbols[j] == symbol)
                {
                    profits[j] += profit;
                    found = true;
                    break;
                }
            }

            // Add new symbol if not found
            if(!found)
            {
                int size = ArraySize(symbols);
                ArrayResize(symbols, size + 1);
                ArrayResize(profits, size + 1);
                symbols[size] = symbol;
                profits[size] = profit;
            }
        }
    }

    // Print summary
    Print("Profit by Symbol:");
    for(int i = 0; i < ArraySize(symbols); i++)
    {
        PrintFormat("  %s: %.2f", symbols[i], profits[i]);
    }
}
```

### Example 6: Export Deals to CSV Format

```mql5
void ExportDealsToCSV()
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    // Print CSV header
    Print("Ticket,Time,Symbol,Type,Entry,Volume,Price,Profit,Commission,Comment");

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            // Get all properties
            string symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
            string comment = HistoryDealGetString(ticket, DEAL_COMMENT);

            datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
            long deal_entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);

            double volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);
            double price = HistoryDealGetDouble(ticket, DEAL_PRICE);
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
            double commission = HistoryDealGetDouble(ticket, DEAL_COMMISSION);

            // Format and print CSV line
            PrintFormat("%d,%s,%s,%d,%d,%.2f,%.5f,%.2f,%.2f,%s",
                       ticket,
                       TimeToString(deal_time, TIME_DATE|TIME_MINUTES|TIME_SECONDS),
                       symbol,
                       deal_type,
                       deal_entry,
                       volume,
                       price,
                       profit,
                       commission,
                       comment);
        }
    }
}
```

## Notes

1. **Deal Selection**: You must call `HistoryDealSelect()` or `HistoryDealGetTicket()` to select a deal before calling `HistoryDealGetString()`.

2. **Empty Comments**: The comment property may be an empty string if no comment was set when the deal was executed.

3. **External ID**: The `DEAL_EXTERNAL_ID` property is used when dealing with external trading systems or exchanges to maintain correlation.

4. **Symbol Validation**: Always verify the symbol name is valid before using it in other functions.

5. **String Comparison**: Use `StringCompare()` for case-insensitive comparison or `StringFind()` for pattern matching.

## Related Functions

- [HistoryDealSelect](historydealselect.md) - Select a deal for further operations
- [HistoryDealGetInteger](historydealgetinteger.md) - Get integer deal properties
- [HistoryDealGetDouble](historydealgetdouble.md) - Get double deal properties
- [HistoryDealGetTicket](historydealgetticket.md) - Get deal ticket by index
- [HistoryDealsTotal](historydeals_total.md) - Get total number of deals
- [HistorySelect](historyselect.md) - Select history for requests

## See Also

- [Deal Properties](../trading_constants.md) - Complete list of deal property enumerations
- [String Functions](../strings.md) - String manipulation functions
