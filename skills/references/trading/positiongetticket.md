# PositionGetTicket

Returns the ticket of a position with the specified index in the list of open positions and **automatically selects the position** to work with using `PositionGetDouble()`, `PositionGetInteger()`, and `PositionGetString()`.

## Function Signature

```mql5
ulong PositionGetTicket(
    int  index     // Position index in list
);
```

## Parameters

| Parameter | Type | Direction | Description |
|-----------|------|-----------|-------------|
| `index` | `int` | [in] | The index of a position in the list of open positions (numeration starts from 0) |

## Return Value

Returns the position ticket as `ulong` if successful.
Returns `0` if the function fails.

## Important Notes

### Auto-Selection Behavior

When `PositionGetTicket()` is called successfully:
- The position at the specified index is **automatically selected**
- The ticket uniquely identifies the position
- You can immediately call `PositionGetDouble()`, `PositionGetInteger()`, `PositionGetString()`
- No need to call `PositionSelect()` or `PositionSelectByTicket()` separately

### Position Mode Differences

**Netting Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_NETTING` and `ACCOUNT_MARGIN_MODE_EXCHANGE`):
- Only one position can exist per symbol
- The ticket usually matches the order used to open the position
- May change due to service operations (e.g., swap charges with re-opening)

**Hedging Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_HEDGING`):
- Multiple positions can be open for one symbol
- Each position has a unique ticket

### Ticket vs Identifier

- **POSITION_TICKET**: May change due to service operations
- **POSITION_IDENTIFIER**: Never changes, always matches the original order

## Code Examples

### Basic Usage

```mql5
//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    //--- Loop through all account positions
    int total = PositionsTotal();
    for(int i = 0; i < total; i++)
    {
        //--- Get ticket of next position (automatically selects position)
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        //--- Get position type and display description
        string type = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY ? "Buy" : "Sell");
        PrintFormat("[%d] Selected position %s #%I64u", i, type, ticket);
    }
    /*
    result:
    [0] Selected position Sell #2810802718
    [1] Selected position Buy #2810802919
    */
}
```

### Get Position by Ticket

```mql5
void GetPositionDetails(ulong ticket)
{
    //--- Find position with this ticket
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong currentTicket = PositionGetTicket(i);

        if(currentTicket == ticket)
        {
            //--- Position is now selected
            string symbol = PositionGetString(POSITION_SYMBOL);
            long type = PositionGetInteger(POSITION_TYPE);
            double volume = PositionGetDouble(POSITION_VOLUME);
            double profit = PositionGetDouble(POSITION_PROFIT);

            PrintFormat("Position #%I64u: %s %s %.2f | Profit: %.2f",
                       ticket, symbol,
                       (type == POSITION_TYPE_BUY ? "BUY" : "SELL"),
                       volume, profit);
            return;
        }
    }

    PrintFormat("Position #%I64u not found", ticket);
}
```

### List All Positions with Tickets

```mql5
void ListAllPositions()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    PrintFormat("=== Open Positions: %d ===", total);

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        string symbol = PositionGetString(POSITION_SYMBOL);
        long type = PositionGetInteger(POSITION_TYPE);
        double volume = PositionGetDouble(POSITION_VOLUME);
        double profit = PositionGetDouble(POSITION_PROFIT);
        long magic = PositionGetInteger(POSITION_MAGIC);

        PrintFormat("#%I64u %s %s %.2f lots | Profit: %.2f | Magic: %d",
                   ticket, symbol,
                   (type == POSITION_TYPE_BUY ? "BUY" : "SELL"),
                   volume, profit, magic);
    }
}
```

### Filter Positions by Magic Number

```mql5
void ListPositionsByMagic(long targetMagic)
{
    int total = PositionsTotal();
    int count = 0;

    PrintFormat("=== Positions with Magic %d ===", targetMagic);

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        long magic = PositionGetInteger(POSITION_MAGIC);

        if(magic == targetMagic)
        {
            string symbol = PositionGetString(POSITION_SYMBOL);
            double profit = PositionGetDouble(POSITION_PROFIT);

            PrintFormat("#%I64u %s | Profit: %.2f",
                       ticket, symbol, profit);
            count++;
        }
    }

    if(count == 0)
        PrintFormat("No positions found with magic %d", targetMagic);
}

void OnStart()
{
    #define MY_EA_MAGIC 123456
    ListPositionsByMagic(MY_EA_MAGIC);
}
```

### Find Most Profitable Position

```mql5
void FindMostProfitablePosition()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    ulong bestTicket = 0;
    double maxProfit = -DBL_MAX;

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        double profit = PositionGetDouble(POSITION_PROFIT);

        if(profit > maxProfit)
        {
            maxProfit = profit;
            bestTicket = ticket;
        }
    }

    //--- Select the best position and display details
    if(bestTicket > 0)
    {
        //--- Find and select again
        for(int i = 0; i < total; i++)
        {
            if(PositionGetTicket(i) == bestTicket)
            {
                string symbol = PositionGetString(POSITION_SYMBOL);
                PrintFormat("Most profitable: #%I64u %s | Profit: %.2f",
                           bestTicket, symbol, maxProfit);
                break;
            }
        }
    }
}
```

### Calculate Total Profit by Symbol

```mql5
void CalculateProfitBySymbol()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    //--- Array to track processed symbols
    string processedSymbols[];

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        string symbol = PositionGetString(POSITION_SYMBOL);

        //--- Check if already processed
        bool found = false;
        for(int j = 0; j < ArraySize(processedSymbols); j++)
        {
            if(processedSymbols[j] == symbol)
            {
                found = true;
                break;
            }
        }

        if(found)
            continue;

        //--- Add to processed list
        int size = ArraySize(processedSymbols);
        ArrayResize(processedSymbols, size + 1);
        processedSymbols[size] = symbol;

        //--- Calculate total profit for this symbol
        double totalProfit = 0;
        double buyVolume = 0;
        double sellVolume = 0;

        for(int j = 0; j < total; j++)
        {
            ulong checkTicket = PositionGetTicket(j);
            if(checkTicket == 0)
                continue;

            string checkSymbol = PositionGetString(POSITION_SYMBOL);
            if(checkSymbol == symbol)
            {
                totalProfit += PositionGetDouble(POSITION_PROFIT);

                long type = PositionGetInteger(POSITION_TYPE);
                double volume = PositionGetDouble(POSITION_VOLUME);

                if(type == POSITION_TYPE_BUY)
                    buyVolume += volume;
                else
                    sellVolume += volume;
            }
        }

        PrintFormat("%s: BUY %.2f | SELL %.2f | Total Profit: %.2f",
                   symbol, buyVolume, sellVolume, totalProfit);
    }
}
```

### Close Positions by Ticket

```mql5
void ClosePositionByTicket(ulong ticket)
{
    //--- Verify position exists
    int total = PositionsTotal();
    bool found = false;

    for(int i = 0; i < total; i++)
    {
        if(PositionGetTicket(i) == ticket)
        {
            found = true;
            break;
        }
    }

    if(!found)
    {
        PrintFormat("Position #%I64u not found", ticket);
        return;
    }

    //--- Prepare trade request
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;
    request.position = ticket;  // Position ticket to close

    //--- Get position details for closing
    string symbol = PositionGetString(POSITION_SYMBOL);
    long type = PositionGetInteger(POSITION_TYPE);
    double volume = PositionGetDouble(POSITION_VOLUME);

    request.symbol = symbol;
    request.volume = volume;
    request.type = (type == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
    request.price = (type == POSITION_TYPE_BUY) ?
                    SymbolInfoDouble(symbol, SYMBOL_BID) :
                    SymbolInfoDouble(symbol, SYMBOL_ASK);
    request.deviation = 10;
    request.magic = PositionGetInteger(POSITION_MAGIC);

    //--- Send close request
    if(!OrderSend(request, result))
    {
        PrintFormat("Failed to close position #%I64u. Error: %d",
                   ticket, GetLastError());
    }
    else
    {
        PrintFormat("Position #%I64u closed successfully. Order: %I64u",
                   ticket, result.order);
    }
}
```

### Error Handling

```mql5
void SafePositionTicketAccess(int index)
{
    //--- Check bounds
    int total = PositionsTotal();
    if(index >= total)
    {
        PrintFormat("Index %d out of bounds (total: %d)", index, total);
        return;
    }

    //--- Get ticket
    ResetLastError();
    ulong ticket = PositionGetTicket(index);

    if(ticket == 0)
    {
        int error = GetLastError();
        PrintFormat("PositionGetTicket(%d) failed with error %d", index, error);
        return;
    }

    //--- Now position is selected, get properties
    string symbol = PositionGetString(POSITION_SYMBOL);

    if(symbol == "")
    {
        Print("Failed to get symbol after successful ticket retrieval");
        return;
    }

    PrintFormat("Successfully selected position #%I64u on %s", ticket, symbol);
}
```

### Store Tickets for Later Processing

```mql5
void ProcessAllPositions()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    //--- Array to store tickets
    ulong tickets[];
    ArrayResize(tickets, total);

    //--- First pass: collect all tickets
    for(int i = 0; i < total; i++)
    {
        tickets[i] = PositionGetTicket(i);
    }

    //--- Second pass: process positions using stored tickets
    for(int i = 0; i < total; i++)
    {
        if(tickets[i] == 0)
            continue;

        //--- Find and select position again
        for(int j = 0; j < total; j++)
        {
            if(PositionGetTicket(j) == tickets[i])
            {
                //--- Process position...
                string symbol = PositionGetString(POSITION_SYMBOL);
                double profit = PositionGetDouble(POSITION_PROFIT);

                PrintFormat("#%I64u %s | Profit: %.2f", tickets[i], symbol, profit);
                break;
            }
        }
    }
}
```

## Best Practices

1. **Always check return value**
   ```mql5
   ulong ticket = PositionGetTicket(i);
   if(ticket == 0) continue;  // Skip failed selection
   ```

2. **Use with PositionsTotal() for iteration**
   ```mql5
   for(int i = 0; i < PositionsTotal(); i++)
   {
       ulong ticket = PositionGetTicket(i);
       //--- Process position...
   }
   ```

3. **No need to call PositionSelectByTicket() separately**
   ```mql5
   //--- Not needed - PositionGetTicket auto-selects
   ulong ticket = PositionGetTicket(i);
   // PositionSelectByTicket(ticket);  // <- Redundant!

   //--- Direct access works immediately
   string symbol = PositionGetString(POSITION_SYMBOL);
   ```

4. **Store tickets for batch operations**
   ```mql5
   //--- Collect tickets first
   ulong tickets[];
   for(int i = 0; i < PositionsTotal(); i++)
   {
       tickets[i] = PositionGetTicket(i);
   }
   //--- Process later...
   ```

5. **Use POSITION_IDENTIFIER for permanent tracking**
   - Ticket may change due to service operations
   - Identifier never changes
   - Use identifier to track position through its lifecycle

## Related Functions

- [PositionsTotal()](positionstotal.md) - Get total number of open positions
- [PositionSelectByTicket()](positionselectbyticket.md) - Select position by ticket
- [PositionGetSymbol()](positiongetsymbol.md) - Get symbol and auto-select
- [PositionGetDouble()](positiongetdouble.md) - Get double properties
- [PositionGetInteger()](positiongetinteger.md) - Get integer properties
- [PositionGetString()](positiongetstring.md) - Get string properties

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [ENUM_POSITION_PROPERTY_INTEGER](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [OrderSend()](ordersend.md) - Send trade requests
