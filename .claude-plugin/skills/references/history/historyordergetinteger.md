# HistoryOrderGetInteger

Returns the value of an integer (long, datetime, bool) property for a historical order.

## Function Signature

```mql5
long HistoryOrderGetInteger(
    ulong ticket_number,        // Order ticket
    ENUM_ORDER_PROPERTY_INTEGER property_id  // Property identifier
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `ticket_number` | `ulong` | Order ticket number |
| `property_id` | `ENUM_ORDER_PROPERTY_INTEGER` | Identifier of the order property to retrieve |

## Return Value

Returns the value of the specified integer property. If the order is not selected or the property is invalid, returns 0.

## Order Integer Properties

| Property | Description | Type |
|----------|-------------|------|
| `ORDER_TICKET` | Order ticket | `long` |
| `ORDER_TIME_SETUP` | Order setup time | `datetime` |
| `ORDER_TIME_SETUP_MSC` | Setup time in milliseconds | `long` |
| `ORDER_TIME_DONE` | Order execution/cancellation time | `datetime` |
| `ORDER_TIME_DONE_MSC` | Execution time in milliseconds | `long` |
| `ORDER_TYPE` | Order type | `ENUM_ORDER_TYPE` |
| `ORDER_STATE` | Order state | `ENUM_ORDER_STATE` |
| `ORDER_EXPIRATION` | Order expiration type | `ENUM_ORDER_TYPE_TIME` |
| `ORDER_TIME_EXPIRATION` | Order expiration time | `datetime` |
| `ORDER_MAGIC` | Expert Advisor ID (magic number) | `long` |
| `ORDER_POSITION_ID` | Position identifier | `long` |
| `ORDER_POSITION_BY_ID` | Opposite position identifier | `long` |
| `ORDER_REASON` | Order reason | `ENUM_ORDER_REASON` |
| `ORDER_FILLING` | Order filling mode | `ENUM_ORDER_TYPE_FILLING` |

## Examples

### Example 1: Get Order Information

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
            datetime setup_time = (datetime)HistoryOrderGetInteger(ticket, ORDER_TIME_SETUP);
            datetime done_time = (datetime)HistoryOrderGetInteger(ticket, ORDER_TIME_DONE);
            long order_type = HistoryOrderGetInteger(ticket, ORDER_TYPE);
            long order_state = HistoryOrderGetInteger(ticket, ORDER_STATE);

            PrintFormat("Order #%d: Setup=%s, Done=%s, Type=%d, State=%d",
                       ticket, TimeToString(setup_time), TimeToString(done_time), order_type, order_state);
        }
    }
}
```

### Example 2: Filter Orders by State

```mql5
void GetOrdersByState(ENUM_ORDER_STATE state_filter)
{
    HistorySelect(0, TimeCurrent());
    int total_orders = HistoryOrdersTotal();
    int count = 0;

    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);
        if(ticket > 0)
        {
            long state = HistoryOrderGetInteger(ticket, ORDER_STATE);

            if(state == state_filter)
            {
                datetime time_setup = (datetime)HistoryOrderGetInteger(ticket, ORDER_TIME_SETUP);
                long order_type = HistoryOrderGetInteger(ticket, ORDER_TYPE);

                PrintFormat("Order #%d: Type=%d, Setup=%s", ticket, order_type, TimeToString(time_setup));
                count++;
            }
        }
    }

    Print("Total orders found: ", count);
}
```

### Example 3: Calculate Order Duration

```mql5
void CalculateOrderDurations()
{
    HistorySelect(0, TimeCurrent());
    int total_orders = HistoryOrdersTotal();

    double total_duration = 0;
    int count = 0;

    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);
        if(ticket > 0)
        {
            long setup_msc = HistoryOrderGetInteger(ticket, ORDER_TIME_SETUP_MSC);
            long done_msc = HistoryOrderGetInteger(ticket, ORDER_TIME_DONE_MSC);

            if(done_msc > setup_msc)
            {
                double duration_seconds = (done_msc - setup_msc) / 1000.0;
                total_duration += duration_seconds;
                count++;

                PrintFormat("Order #%d duration: %.2f seconds", ticket, duration_seconds);
            }
        }
    }

    if(count > 0)
    {
        PrintFormat("Average order duration: %.2f seconds", total_duration / count);
    }
}
```

## Related Functions

- [HistoryOrderSelect](historyorderselect.md) - Select an order
- [HistoryOrderGetDouble](historyordergetdouble.md) - Get double properties
- [HistoryOrderGetString](historyordergetstring.md) - Get string properties
- [HistoryOrderGetTicket](historyordergetticket.md) - Get order ticket by index
