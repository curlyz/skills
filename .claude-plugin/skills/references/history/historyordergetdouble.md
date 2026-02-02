# HistoryOrderGetDouble

Returns the value of a double property for a historical order.

## Function Signature

```mql5
double HistoryOrderGetDouble(
    ulong ticket_number,        // Order ticket
    ENUM_ORDER_PROPERTY_DOUBLE property_id  // Property identifier
);
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `ticket_number` | `ulong` | Order ticket number |
| `property_id` | `ENUM_ORDER_PROPERTY_DOUBLE` | Identifier of the order property to retrieve |

## Return Value

Returns the value of the specified double property. If the order is not selected or the property is invalid, returns 0. To get error information, call `GetLastError()`.

## Order Double Properties

| Property | Description | Type |
|----------|-------------|------|
| `ORDER_VOLUME_INITIAL` | Initial order volume | `double` |
| `ORDER_VOLUME_CURRENT` | Current (remaining) order volume | `double` |
| `ORDER_PRICE_OPEN` | Order price | `double` |
| `ORDER_SL` | Stop Loss level | `double` |
| `ORDER_TP` | Take Profit level | `double` |
| `ORDER_PRICE_CURRENT` | Current price for the order symbol | `double` |
| `ORDER_PRICE_STOPLIMIT` | Stop Limit price | `double` |

## Error Handling

Possible error codes:
- **4754** - Order not selected (call `HistoryOrderSelect()` first)
- **4051** - Invalid parameter (invalid property ID)

## Examples

### Example 1: Get Order Price and Volume

```mql5
void OnStart()
{
    // Select history for the current symbol
    HistorySelect(0, TimeCurrent());

    // Get total orders
    int total_orders = HistoryOrdersTotal();

    // Iterate through all orders
    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);

        if(ticket > 0)
        {
            // Get order price
            double price_open = HistoryOrderGetDouble(ticket, ORDER_PRICE_OPEN);

            // Get initial volume
            double volume_initial = HistoryOrderGetDouble(ticket, ORDER_VOLUME_INITIAL);

            // Get current volume
            double volume_current = HistoryOrderGetDouble(ticket, ORDER_VOLUME_CURRENT);

            // Get stop loss and take profit
            double sl = HistoryOrderGetDouble(ticket, ORDER_SL);
            double tp = HistoryOrderGetDouble(ticket, ORDER_TP);

            PrintFormat("Order #%d: Price=%.5f, Initial=%.2f, Current=%.2f, SL=%.5f, TP=%.5f",
                       ticket, price_open, volume_initial, volume_current, sl, tp);
        }
    }
}
```

### Example 2: Get Stop Loss and Take Profit Levels

```mql5
void GetOrderRiskLevels(ulong order_ticket)
{
    // Select the specific order
    if(!HistoryOrderSelect(order_ticket))
    {
        Print("Failed to select order. Error: ", GetLastError());
        return;
    }

    // Get order properties
    double price_open = HistoryOrderGetDouble(order_ticket, ORDER_PRICE_OPEN);
    double sl = HistoryOrderGetDouble(order_ticket, ORDER_SL);
    double tp = HistoryOrderGetDouble(order_ticket, ORDER_TP);
    double volume = HistoryOrderGetDouble(order_ticket, ORDER_VOLUME_INITIAL);

    Print("Order Risk Management:");
    PrintFormat("  Ticket: %d", order_ticket);
    PrintFormat("  Open Price: %.5f", price_open);
    PrintFormat("  Stop Loss: %.5f", sl);
    PrintFormat("  Take Profit: %.5f", tp);
    PrintFormat("  Volume: %.2f lots", volume);

    // Calculate risk/reward ratio
    if(sl > 0 && tp > 0)
    {
        double risk = MathAbs(price_open - sl);
        double reward = MathAbs(tp - price_open);
        double rr_ratio = (risk > 0) ? reward / risk : 0;

        PrintFormat("  Risk: %.5f points (%.2f)", risk, risk * volume);
        PrintFormat("  Reward: %.5f points (%.2f)", reward, reward * volume);
        PrintFormat("  Risk/Reward Ratio: 1:%.2f", rr_ratio);
    }
}
```

### Example 3: Analyze Fill Rates

```mql5
void AnalyzeOrderFillRates()
{
    HistorySelect(0, TimeCurrent());

    int total_orders = HistoryOrdersTotal();

    double total_initial_volume = 0;
    double total_filled_volume = 0;

    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);

        if(ticket > 0)
        {
            double volume_initial = HistoryOrderGetDouble(ticket, ORDER_VOLUME_INITIAL);
            double volume_current = HistoryOrderGetDouble(ticket, ORDER_VOLUME_CURRENT);

            total_initial_volume += volume_initial;
            total_filled_volume += (volume_initial - volume_current);
        }
    }

    if(total_initial_volume > 0)
    {
        double fill_rate = (total_filled_volume / total_initial_volume) * 100;

        Print("Order Fill Rate Analysis:");
        PrintFormat("  Total Orders: %d", total_orders);
        PrintFormat("  Total Initial Volume: %.2f lots", total_initial_volume);
        PrintFormat("  Total Filled Volume: %.2f lots", total_filled_volume);
        PrintFormat("  Overall Fill Rate: %.2f%%", fill_rate);
    }
}
```

### Example 4: Find Pending Limit Orders

```mql5
void FindLimitOrdersNearPrice(double target_price, double tolerance)
{
    HistorySelect(0, TimeCurrent());

    int total_orders = HistoryOrdersTotal();
    int count = 0;

    PrintFormat("Searching for limit orders near %.5f (tolerance: %.5f)...",
               target_price, tolerance);

    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);

        if(ticket > 0)
        {
            long order_type = HistoryOrderGetInteger(ticket, ORDER_TYPE);
            long order_state = HistoryOrderGetInteger(ticket, ORDER_STATE);

            // Check if it's a limit order and was filled or expired
            if((order_type == ORDER_TYPE_BUY_LIMIT || order_type == ORDER_TYPE_SELL_LIMIT) &&
               (order_state == ORDER_STATE_FILLED || order_state == ORDER_STATE_EXPIRED))
            {
                double price = HistoryOrderGetDouble(ticket, ORDER_PRICE_OPEN);

                if(MathAbs(price - target_price) <= tolerance)
                {
                    datetime time_setup = (datetime)HistoryOrderGetInteger(ticket, ORDER_TIME_SETUP);
                    datetime time_done = (datetime)HistoryOrderGetInteger(ticket, ORDER_TIME_DONE);
                    double volume = HistoryOrderGetDouble(ticket, ORDER_VOLUME_INITIAL);

                    PrintFormat("  Order #%d: Price=%.5f, Volume=%.2f, Setup=%s, Done=%s",
                               ticket, price, volume,
                               TimeToString(time_setup), TimeToString(time_done));
                    count++;
                }
            }
        }
    }

    Print("Total orders found: ", count);
}
```

### Example 5: Calculate Average Order Size

```mql5
void CalculateAverageOrderSize(datetime start_date, datetime end_date)
{
    if(!HistorySelect(start_date, end_date))
    {
        Print("Failed to select history");
        return;
    }

    int total_orders = HistoryOrdersTotal();

    if(total_orders == 0)
    {
        Print("No orders in the specified period");
        return;
    }

    double total_volume = 0;
    int count = 0;

    for(int i = 0; i < total_orders; i++)
    {
        ulong ticket = HistoryOrderGetTicket(i);

        if(ticket > 0)
        {
            double volume = HistoryOrderGetDouble(ticket, ORDER_VOLUME_INITIAL);
            total_volume += volume;
            count++;
        }
    }

    double avg_volume = total_volume / count;

    Print("Order Size Statistics:");
    PrintFormat("  Period: %s to %s",
               TimeToString(start_date, TIME_DATE|TIME_SECONDS),
               TimeToString(end_date, TIME_DATE|TIME_SECONDS));
    PrintFormat("  Total Orders: %d", count);
    PrintFormat("  Total Volume: %.2f lots", total_volume);
    PrintFormat("  Average Order Size: %.2f lots", avg_volume);
}
```

### Example 6: Get Complete Order Information

```mql5
void GetFullOrderInfo(ulong order_ticket)
{
    if(!HistoryOrderSelect(order_ticket))
    {
        Print("Failed to select order. Error: ", GetLastError());
        return;
    }

    Print("Complete Order Information:");

    // Double properties
    Print("Double Properties:");
    PrintFormat("  Initial Volume: %.2f", HistoryOrderGetDouble(order_ticket, ORDER_VOLUME_INITIAL));
    PrintFormat("  Current Volume: %.2f", HistoryOrderGetDouble(order_ticket, ORDER_VOLUME_CURRENT));
    PrintFormat("  Open Price: %.5f", HistoryOrderGetDouble(order_ticket, ORDER_PRICE_OPEN));
    PrintFormat("  Stop Loss: %.5f", HistoryOrderGetDouble(order_ticket, ORDER_SL));
    PrintFormat("  Take Profit: %.5f", HistoryOrderGetDouble(order_ticket, ORDER_TP));
    PrintFormat("  Current Price: %.5f", HistoryOrderGetDouble(order_ticket, ORDER_PRICE_CURRENT));

    // Integer properties
    Print("Integer Properties:");
    PrintFormat("  Type: %d", HistoryOrderGetInteger(order_ticket, ORDER_TYPE));
    PrintFormat("  State: %d", HistoryOrderGetInteger(order_ticket, ORDER_STATE));
    PrintFormat("  Time Setup: %s", TimeToString((datetime)HistoryOrderGetInteger(order_ticket, ORDER_TIME_SETUP)));
    PrintFormat("  Time Done: %s", TimeToString((datetime)HistoryOrderGetInteger(order_ticket, ORDER_TIME_DONE)));

    // String properties
    Print("String Properties:");
    PrintFormat("  Symbol: %s", HistoryOrderGetString(order_ticket, ORDER_SYMBOL));
    PrintFormat("  Comment: %s", HistoryOrderGetString(order_ticket, ORDER_COMMENT));
}
```

## Notes

1. **Order Selection**: You must call `HistoryOrderSelect()` or `HistoryOrderGetTicket()` to select an order before calling `HistoryOrderGetDouble()`.

2. **Volume Properties**: `ORDER_VOLUME_INITIAL` shows the requested volume, while `ORDER_VOLUME_CURRENT` shows the unfilled portion (for partially filled orders).

3. **Price Current**: `ORDER_PRICE_CURRENT` returns the current market price for the order's symbol, not the order's execution price.

4. **Stop Limit Price**: `ORDER_PRICE_STOPLIMIT` is only relevant for StopLimit orders and specifies the limit order price after the stop is triggered.

5. **Property Validation**: Always check return values and use `GetLastError()` to diagnose issues.

6. **SL/TP Values**: Stop Loss and Take Profit may be 0 if not set for the order.

## Related Functions

- [HistoryOrderSelect](historyorderselect.md) - Select an order for further operations
- [HistoryOrderGetInteger](historyordergetinteger.md) - Get integer order properties
- [HistoryOrderGetString](historyordergetstring.md) - Get string order properties
- [HistoryOrderGetTicket](historyordergetticket.md) - Get order ticket by index
- [HistoryOrdersTotal](historyorderstotal.md) - Get total number of orders
- [HistorySelect](historyselect.md) - Select history for requests

## See Also

- [Order Properties](../trading_constants.md) - Complete list of order property enumerations
- [Order Types](order_functions.md) - Order type constants
- [Current Orders](ordersend.md) - Working with active orders
