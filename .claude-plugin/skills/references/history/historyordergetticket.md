# HistoryOrderGetTicket

Returns the order ticket for the specified index in the list of historical orders.

## Function Signature

```mql5
ulong HistoryOrderGetTicket(
    int index  // Index in the list of orders
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `index` | `int` | Index in the list of historical orders (0 to `HistoryOrdersTotal()-1`) |

## Return Value

Returns the order ticket number if successful (also selects the order), or 0 on failure.

## Examples

### Example 1: Iterate Through All Orders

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
            datetime time_setup = (datetime)HistoryOrderGetInteger(ticket, ORDER_TIME_SETUP);
            string symbol = HistoryOrderGetString(ticket, ORDER_SYMBOL);

            PrintFormat("Order #%d: %s [%s]", ticket, TimeToString(time_setup), symbol);
        }
    }
}
```

### Example 2: Get Last N Orders

```mql5
void GetLastOrders(int count)
{
    HistorySelect(0, TimeCurrent());
    int total_orders = HistoryOrdersTotal();
    int start_index = MathMax(0, total_orders - count);

    for(int i = start_index; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);
        if(ticket > 0)
        {
            Print("Order #", ticket);
        }
    }
}
```

## Related Functions

- [HistoryOrdersTotal](historyorderstotal.md) - Get total number of orders
- [HistoryOrderSelect](historyorderselect.md) - Select order by ticket
- [HistoryDealGetTicket](historydealgetticket.md) - Get deal ticket by index
