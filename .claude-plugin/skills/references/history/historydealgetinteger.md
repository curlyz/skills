# HistoryDealGetInteger

Returns the value of an integer (long, datetime, bool) property for a historical deal.

## Function Signature

```mql5
long HistoryDealGetInteger(
    ulong ticket_number,        // Deal ticket
    ENUM_DEAL_PROPERTY_INTEGER property_id  // Property identifier
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `ticket_number` | `ulong` | Deal ticket number |
| `property_id` | `ENUM_DEAL_PROPERTY_INTEGER` | Identifier of the deal property to retrieve |

## Return Value

Returns the value of the specified integer property. If the deal is not selected or the property is invalid, returns 0. To get error information, call `GetLastError()`.

## Deal Integer Properties

| Property | Description | Type |
|----------|-------------|------|
| `DEAL_TICKET` | Deal ticket (unique identifier) | `long` |
| `DEAL_TIME` | Deal execution time | `datetime` |
| `DEAL_TIME_MSC` | Deal execution time in milliseconds | `long` |
| `DEAL_TYPE` | Deal type (buy/sell/balance/credit) | `ENUM_DEAL_TYPE` |
| `DEAL_ENTRY` | Deal entry type (in/out/out by) | `ENUM_DEAL_ENTRY_TYPE` |
| `DEAL_MAGIC` | Expert Advisor ID (magic number) | `long` |
| `DEAL_REASON` | Deal reason | `ENUM_DEAL_REASON` |
| `DEAL_POSITION_ID` | Position identifier | `long` |

## Deal Type Enumeration (ENUM_DEAL_TYPE)

| Value | Description |
|-------|-------------|
| `DEAL_TYPE_BUY` | Buy deal |
| `DEAL_TYPE_SELL` | Sell deal |
| `DEAL_TYPE_BALANCE` | Balance operation (deposit/withdrawal) |
| `DEAL_TYPE_CREDIT` | Credit operation |
| `DEAL_TYPE_CHARGE` | Additional charge |
| `DEAL_TYPE_CORRECTION` | Correction entry |
| `DEAL_TYPE_BONUS` | Bonus |
| `DEAL_TYPE_COMMISSION` | Additional commission |
| `DEAL_TYPE_COMMISSION_DAILY` | Daily commission |
| `DEAL_TYPE_COMMISSION_MONTHLY` | Monthly commission |
| `DEAL_TYPE_COMMISSION_AGENT_DAILY` | Daily agent commission |
| `DEAL_TYPE_COMMISSION_AGENT_MONTHLY` | Monthly agent commission |
| `DEAL_TYPE_INTEREST` | Interest rate |
| `DEAL_TYPE_BUY_CANCELED` | Canceled buy deal |
| `DEAL_TYPE_SELL_CANCELED` | Canceled sell deal |

## Deal Entry Type Enumeration (ENUM_DEAL_ENTRY_TYPE)

| Value | Description |
|-------|-------------|
| `DEAL_ENTRY_IN` | Entry in (position opening) |
| `DEAL_ENTRY_OUT` | Entry out (position closing) |
| `DEAL_ENTRY_OUT_BY` | Entry out by (position closing by opposite position) |

## Deal Reason Enumeration (ENUM_DEAL_REASON)

| Value | Description |
|-------|-------------|
| `DEAL_REASON_CLIENT` | Order placed from desktop terminal |
| `DEAL_REASON_MOBILE` | Order placed from mobile application |
| `DEAL_REASON_WEB` | Order placed from web platform |
| `DEAL_REASON_EXPERT` | Order placed by Expert Advisor or script |
| `DEAL_REASON_SL` | Deal executed as a result of Stop Loss activation |
| `DEAL_REASON_TP` | Deal executed as a result of Take Profit activation |
| `DEAL_REASON_SO` | Deal executed as a result of Stop Out event |
| `DEAL_REASON_ROLLOVER` | Deal executed as a result of rollover |
| `DEAL_REASON_VMARGIN` | Deal executed to call variation margin |
| `DEAL_REASON_SPLIT` | Deal executed as a result of split/payout |

## Error Handling

Possible error codes:
- **4753** - Deal not selected (call `HistoryDealSelect()` first)
- **4051** - Invalid parameter (invalid property ID)

## Examples

### Example 1: Get Basic Deal Information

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
            // Get deal properties
            datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
            long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
            long deal_entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);
            long magic = HistoryDealGetInteger(ticket, DEAL_MAGIC);
            long pos_id = HistoryDealGetInteger(ticket, DEAL_POSITION_ID);

            PrintFormat("Deal #%d: Time=%s, Type=%d, Entry=%d, Magic=%d, PosID=%d",
                       ticket, TimeToString(deal_time), deal_type, deal_entry, magic, pos_id);
        }
    }
}
```

### Example 2: Filter Deals by Type

```mql5
void GetDealTypesCount()
{
    HistorySelect(0, TimeCurrent());

    int buy_deals = 0;
    int sell_deals = 0;
    int balance_ops = 0;

    int total_deals = HistoryDealsTotal();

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
            }
        }
    }

    Print("Deal Statistics:");
    PrintFormat("  Buy deals: %d", buy_deals);
    PrintFormat("  Sell deals: %d", sell_deals);
    PrintFormat("  Balance operations: %d", balance_ops);
}
```

### Example 3: Get Deals by Magic Number

```mql5
void GetDealsByMagic(long magic_number)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();
    int count = 0;

    PrintFormat("Searching for deals with Magic Number=%d...", magic_number);

    for(int i = 0; i < total_deals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);

        if(ticket > 0)
        {
            long magic = HistoryDealGetInteger(ticket, DEAL_MAGIC);

            if(magic == magic_number)
            {
                datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
                long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
                long deal_entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);

                PrintFormat("  Deal #%d: Time=%s, Type=%d, Entry=%d",
                           ticket, TimeToString(deal_time), deal_type, deal_entry);
                count++;
            }
        }
    }

    Print("Total deals found: ", count);
}
```

### Example 4: Track Position Lifecycle

```mql5
void TrackPositionHistory(long position_id)
{
    HistorySelect(0, TimeCurrent());

    int total_deals = HistoryDealsTotal();

    PrintFormat("Tracking Position ID=%d:", position_id);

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
                long deal_reason = HistoryDealGetInteger(ticket, DEAL_REASON);

                string entry_str = "";
                switch(deal_entry)
                {
                    case DEAL_ENTRY_IN: entry_str = "IN"; break;
                    case DEAL_ENTRY_OUT: entry_str = "OUT"; break;
                    case DEAL_ENTRY_OUT_BY: entry_str = "OUT BY"; break;
                }

                string reason_str = "";
                switch(deal_reason)
                {
                    case DEAL_REASON_EXPERT: reason_str = "EA"; break;
                    case DEAL_REASON_SL: reason_str = "Stop Loss"; break;
                    case DEAL_REASON_TP: reason_str = "Take Profit"; break;
                    case DEAL_REASON_SO: reason_str = "Stop Out"; break;
                    default: reason_str = "Client"; break;
                }

                double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);

                PrintFormat("  %s: Deal #%d, Type=%s, Entry=%s, Reason=%s, Profit=%.2f",
                           TimeToString(deal_time), ticket,
                           (deal_type == DEAL_TYPE_BUY) ? "BUY" : "SELL",
                           entry_str, reason_str, profit);
            }
        }
    }
}
```

### Example 5: Get Deal with Millisecond Precision

```mql5
void PrintDealWithMilliseconds(ulong deal_ticket)
{
    if(!HistoryDealSelect(deal_ticket))
    {
        Print("Failed to select deal. Error: ", GetLastError());
        return;
    }

    // Get deal time in milliseconds
    long time_msc = HistoryDealGetInteger(deal_ticket, DEAL_TIME_MSC);
    datetime time_sec = (datetime)HistoryDealGetInteger(deal_ticket, DEAL_TIME);
    int milliseconds = (int)(time_msc % 1000);

    PrintFormat("Deal #%d executed at: %s.%03d",
               deal_ticket, TimeToString(time_sec, TIME_DATE|TIME_SECONDS), milliseconds);

    // Get other properties
    long deal_type = HistoryDealGetInteger(deal_ticket, DEAL_TYPE);
    long deal_entry = HistoryDealGetInteger(deal_ticket, DEAL_ENTRY);
    long deal_reason = HistoryDealGetInteger(deal_ticket, DEAL_REASON);

    PrintFormat("  Type: %d, Entry: %d, Reason: %d", deal_type, deal_entry, deal_reason);
}
```

## Notes

1. **Deal Selection**: You must call `HistoryDealSelect()` or `HistoryDealGetTicket()` to select a deal before calling `HistoryDealGetInteger()`.

2. **Time Properties**: `DEAL_TIME` returns seconds since epoch, while `DEAL_TIME_MSC` returns milliseconds since epoch for higher precision.

3. **Position ID**: Use `DEAL_POSITION_ID` to group deals by position. This ID remains constant throughout the position's lifecycle.

4. **Magic Number**: `DEAL_MAGIC` identifies which Expert Advisor created the deal. A value of 0 indicates a manually placed deal.

5. **Property Validation**: Always check return values and use `GetLastError()` to diagnose issues.

## Related Functions

- [HistoryDealSelect](historydealselect.md) - Select a deal for further operations
- [HistoryDealGetDouble](historydealgetdouble.md) - Get double deal properties
- [HistoryDealGetString](historydealgetstring.md) - Get string deal properties
- [HistoryDealGetTicket](historydealgetticket.md) - Get deal ticket by index
- [HistoryDealsTotal](historydeals_total.md) - Get total number of deals
- [HistorySelect](historyselect.md) - Select history for requests

## See Also

- [Deal Properties](../trading_constants.md) - Complete list of deal property enumerations
- [Order Properties](historyordergetinteger.md) - Historical order properties
- [Position Properties](../trading_functions.md) - Current position properties
