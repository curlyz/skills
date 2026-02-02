# HistoryOrderGetString

Returns the value of a string property for a historical order.

## Function Signature

```mql5
string HistoryOrderGetString(
    ulong ticket_number,        // Order ticket
    ENUM_ORDER_PROPERTY_STRING property_id  // Property identifier
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `ticket_number` | `ulong` | Order ticket number |
| `property_id` | `ENUM_ORDER_PROPERTY_STRING` | Identifier of the order property to retrieve |

## Return Value

Returns the value of the specified string property. Returns empty string on error.

## Order String Properties

| Property | Description | Type |
|----------|-------------|------|
| `ORDER_SYMBOL` | Symbol name | `string` |
| `ORDER_COMMENT` | Order comment | `string` |
| `ORDER_EXTERNAL_ID` | External system identifier | `string` |

## Examples

### Example 1: Get Order Symbol and Comment

```mql5
void OnStart()
{
    HistorySelect(0, TimeCurrent());
    int total_orders = HistoryOrdersTotal();

    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);
        if(ticket > 0)
        {
            string symbol = HistoryOrderGetString(ticket, ORDER_SYMBOL);
            string comment = HistoryOrderGetString(ticket, ORDER_COMMENT);

            PrintFormat("Order #%d [%s]: Comment='%s'", ticket, symbol, comment);
        }
    }
}
```

### Example 2: Find Orders by Comment

```mql5
void FindOrdersByComment(string search_text)
{
    HistorySelect(0, TimeCurrent());
    int total_orders = HistoryOrdersTotal();

    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);
        if(ticket > 0)
        {
            string comment = HistoryOrderGetString(ticket, ORDER_COMMENT);

            if(StringFind(comment, search_text) >= 0)
            {
                string symbol = HistoryOrderGetString(ticket, ORDER_SYMBOL);
                PrintFormat("Order #%d [%s]: %s", ticket, symbol, comment);
            }
        }
    }
}
```

## Related Functions

- [HistoryOrderSelect](historyorderselect.md) - Select an order
- [HistoryOrderGetInteger](historyordergetinteger.md) - Get integer properties
- [HistoryOrderGetDouble](historyordergetdouble.md) - Get double properties
