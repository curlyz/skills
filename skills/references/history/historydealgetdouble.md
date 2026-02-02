# HistoryDealGetDouble

Returns the value of a double property for a historical deal.

## Function Signature

```mql5
double HistoryDealGetDouble(
    ulong ticket_number,       // Deal ticket
    ENUM_DEAL_PROPERTY_DOUBLE property_id  // Property identifier
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `ticket_number` | `ulong` | Deal ticket number |
| `property_id` | `ENUM_DEAL_PROPERTY_DOUBLE` | Identifier of the deal property to retrieve |

## Return Value

Returns the value of the specified double property. If the deal is not selected or the property is invalid, returns 0. To get error information, call `GetLastError()`.

## Deal Double Properties

| Property | Description | Type |
|----------|-------------|------|
| `DEAL_VOLUME` | Deal volume | `double` |
| `DEAL_PRICE` | Deal price | `double` |
| `DEAL_COMMISSION` | Deal commission | `double` |
| `DEAL_SWAP` | Deal swap | `double` |
| `DEAL_PROFIT` | Deal profit | `double` |
| `DEAL_FEE` | Deal fee | `double` |

## Error Handling

Possible error codes:
- **4753** - Deal not selected (call `HistoryDealSelect()` first)
- **4051** - Invalid parameter (invalid property ID)

## Examples

### Example 1: Get Deal Price and Volume

```mql5
void OnStart()
{
    // Select history for the current symbol
    HistorySelect(0, TimeCurrent());

    // Get total deals
    int total_deals = HistoryDealsTotal();

    // Iterate through all deals
    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            // Get deal price
            double price = HistoryDealGetDouble(ticket, DEAL_PRICE);

            // Get deal volume
            double volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);

            // Get deal profit
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            PrintFormat("Deal #%d: Price=%.5f, Volume=%.2f, Profit=%.2f",
                       ticket, price, volume, profit);
        }
    }
}
```

### Example 2: Calculate Total Commission

```mql5
double CalculateTotalCommission(datetime startDate, datetime endDate)
{
    // Select history for the specified period
    if(!HistorySelect(startDate, endDate))
    {
        Print("Failed to select history. Error: ", GetLastError());
        return 0;
    }

    double total_commission = 0;
    int total_deals = HistoryDealsTotal();

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            double commission = HistoryDealGetDouble(ticket, DEAL_COMMISSION);
            total_commission += commission;
        }
    }

    return total_commission;
}
```

### Example 3: Get Deal Financial Summary

```mql5
void GetDealSummary(ulong deal_ticket)
{
    // Select the specific deal
    if(!HistoryDealSelect(deal_ticket))
    {
        Print("Failed to select deal. Error: ", GetLastError());
        return;
    }

    // Get all double properties
    double volume = HistoryDealGetDouble(deal_ticket, DEAL_VOLUME);
    double price = HistoryDealGetDouble(deal_ticket, DEAL_PRICE);
    double commission = HistoryDealGetDouble(deal_ticket, DEAL_COMMISSION);
    double swap = HistoryDealGetDouble(deal_ticket, DEAL_SWAP);
    double profit = HistoryDealGetDouble(deal_ticket, DEAL_PROFIT);
    double fee = HistoryDealGetDouble(deal_ticket, DEAL_FEE);

    Print("Deal Financial Summary:");
    PrintFormat("  Volume: %.2f lots", volume);
    PrintFormat("  Price: %.5f", price);
    PrintFormat("  Commission: %.2f", commission);
    PrintFormat("  Swap: %.2f", swap);
    PrintFormat("  Profit: %.2f", profit);
    PrintFormat("  Fee: %.2f", fee);
    PrintFormat("  Net Result: %.2f", profit + commission + swap + fee);
}
```

### Example 4: Filter Deals by Profit Range

```mql5
void GetProfitableDeals(double minProfit, double maxProfit)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();
    int count = 0;

    Print("Deals with profit between ", minProfit, " and ", maxProfit, ":");

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

            if(profit >= minProfit && profit <= maxProfit)
            {
                double volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);
                double price = HistoryDealGetDouble(ticket, DEAL_PRICE);

                PrintFormat("  Deal #%d: Volume=%.2f, Price=%.5f, Profit=%.2f",
                           ticket, volume, price, profit);
                count++;
            }
        }
    }

    Print("Total deals found: ", count);
}
```

## Notes

1. **Deal Selection**: You must call `HistoryDealSelect()` or `HistoryDealGetTicket()` to select a deal before calling `HistoryDealGetDouble()`.

2. **History Range**: Use `HistorySelect()` to set the date range for history requests before accessing deal data.

3. **Property Validation**: Always check return values and use `GetLastError()` to diagnose issues.

4. **Performance**: When iterating through many deals, consider caching values or processing in batches.

## Related Functions

- [HistoryDealSelect](historydealselect.md) - Select a deal for further operations
- [HistoryDealGetInteger](historydealgetinteger.md) - Get integer deal properties
- [HistoryDealGetString](historydealgetstring.md) - Get string deal properties
- [HistoryDealGetTicket](historydealgetticket.md) - Get deal ticket by index
- [HistoryDealsTotal](historydeals_total.md) - Get total number of deals
- [HistorySelect](historyselect.md) - Select history for requests

## See Also

- [Deal Properties](../trading_constants.md) - Complete list of deal property enumerations
- [HistoryAccess](historyselect.md) - Working with trade history
