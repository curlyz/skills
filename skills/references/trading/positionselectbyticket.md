# PositionSelectByTicket

Selects an open position to work with based on the ticket number specified in the position. Returns `true` if successful, `false` otherwise. Call `GetLastError()` for error details.

## Function Signature

```mql5
bool PositionSelectByTicket(
    ulong  ticket     // Position ticket
);
```

## Parameters

| Parameter | Type | Direction | Description |
|-----------|------|-----------|-------------|
| `ticket` | `ulong` | [in] | Position ticket number |

## Return Value

Returns `true` if the position is successfully selected.
Returns `false` if selection fails.

## Important Notes

### Advantages Over PositionSelect()

**PositionSelectByTicket()** is more precise than `PositionSelect(symbol)` because:
- In **Hedging Mode**: Multiple positions can exist for one symbol
- `PositionSelect(symbol)` selects the position with the lowest ticket
- `PositionSelectByTicket()` selects the exact position you want

### Data Caching Behavior

Similar to `PositionSelect()`:
- Copies position data into program environment
- Further calls to `PositionGetDouble()`, `PositionGetInteger()`, `PositionGetString()` return cached data
- Position may change or disappear, but cached data remains
- **Recommendation**: Call `PositionSelectByTicket()` right before accessing properties

### Position Mode Differences

**Netting Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_NETTING` and `ACCOUNT_MARGIN_MODE_EXCHANGE`):
- Only one position per symbol
- `PositionSelectByTicket()` works but `PositionSelect(symbol)` is simpler

**Hedging Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_HEDGING`):
- Multiple positions per symbol
- `PositionSelectByTicket()` is essential for specific position selection

## Code Examples

### Basic Usage - Open and Select Position

```mql5
#define EXPERT_MAGIC 123456   // MagicNumber

//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    //--- Declare and initialize request and result structures
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    //--- Fill in trade request parameters to open a long position
    request.action    = TRADE_ACTION_DEAL;                         // Trading operation type
    request.symbol    = Symbol();                                  // Symbol
    request.volume    = 0.1;                                       // Volume of 0.1 lot
    request.type      = ORDER_TYPE_BUY;                            // Order type
    request.price     = SymbolInfoDouble(Symbol(), SYMBOL_ASK);    // Open price
    request.deviation = 5;                                         // Allowed deviation from price
    request.magic     = EXPERT_MAGIC;                              // Order MagicNumber

    //--- Send request. If failed to send, display error code and complete operation
    if(!OrderSend(request, result))
    {
        PrintFormat("OrderSend error %d", GetLastError());
        return;
    }

    //--- Display operation data
    PrintFormat("Trade request result: retcode: %u, deal: %I64u, order: %I64u",
               result.retcode, result.deal, result.order);

    //--- Get position ticket from trade operation result and select position by ticket
    //--- The ticket of a newly opened position corresponds to the ticket of the order that generated the deal
    ulong ticket = result.order;
    ResetLastError();

    if(!PositionSelectByTicket(ticket))
    {
        PrintFormat("PositionSelectByTicket(%I64u) failed. Error %d", ticket, GetLastError());
        return;
    }

    //--- Display data of position selected by ticket in the journal
    ENUM_POSITION_TYPE type  = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    long               time  = PositionGetInteger(POSITION_TIME_MSC);
    double             price = PositionGetDouble(POSITION_PRICE_OPEN);
    double             volume= PositionGetDouble(POSITION_VOLUME);
    string             symbol= PositionGetString(POSITION_SYMBOL);
    int                digits= (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

    PrintFormat("Current selected position: %s %.2f %s #%I64u at %.*f, %s",
               symbol, volume, (type == POSITION_TYPE_BUY ? "Buy" : "Sell"),
               ticket, digits, price, TimeMscToString(time));
    /*
    result:
    Trade request result: retcode: 10009, deal: 2778100901, order: 2803905975
    Current selected position: EURUSD 0.10 Buy #2803905975 at 1.10672, 2024.09.02 12:09:51.239
    */
}

//+------------------------------------------------------------------+
//| Return time with milliseconds                                     |
//+------------------------------------------------------------------+
string TimeMscToString(const long time_msc, int flags = TIME_DATE | TIME_MINUTES | TIME_SECONDS)
{
    return(TimeToString(time_msc / 1000, flags) + "." + IntegerToString(time_msc % 1000, 3, '0'));
}
```

### Modify Position by Ticket

```mql5
bool ModifyPositionSLTP(ulong ticket, double newSL, double newTP)
{
    //--- Select position by ticket
    if(!PositionSelectByTicket(ticket))
    {
        PrintFormat("Failed to select position #%I64u", ticket);
        return false;
    }

    //--- Get current values
    string symbol = PositionGetString(POSITION_SYMBOL);
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);

    //--- Prepare trade request
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_SLTP;
    request.position = ticket;
    request.symbol = symbol;
    request.sl = newSL;
    request.tp = newTP;

    //--- Send modification request
    ResetLastError();
    if(!OrderSend(request, result))
    {
        PrintFormat("Failed to modify position #%I64u. Error: %d",
                   ticket, GetLastError());
        return false;
    }

    PrintFormat("Position #%I64u modified: SL %.5f -> %.5f, TP %.5f -> %.5f",
               ticket, currentSL, newSL, currentTP, newTP);
    return true;
}
```

### Close Position by Ticket

```mql5
bool ClosePositionByTicket(ulong ticket)
{
    //--- Select position to verify it exists
    if(!PositionSelectByTicket(ticket))
    {
        PrintFormat("Position #%I64u not found", ticket);
        return false;
    }

    //--- Get position details
    string symbol = PositionGetString(POSITION_SYMBOL);
    long type = PositionGetInteger(POSITION_TYPE);
    double volume = PositionGetDouble(POSITION_VOLUME);

    //--- Prepare trade request
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;
    request.position = ticket;          // Position ticket to close
    request.symbol = symbol;
    request.volume = volume;
    request.type = (type == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
    request.price = (type == POSITION_TYPE_BUY) ?
                    SymbolInfoDouble(symbol, SYMBOL_BID) :
                    SymbolInfoDouble(symbol, SYMBOL_ASK);
    request.deviation = 10;
    request.magic = PositionGetInteger(POSITION_MAGIC);

    //--- Send close request
    ResetLastError();
    if(!OrderSend(request, result))
    {
        PrintFormat("Failed to close position #%I64u. Error: %d",
                   ticket, GetLastError());
        return false;
    }

    PrintFormat("Position #%I64u closed successfully. Order: %I64u, Deal: %I64u",
               ticket, result.order, result.deal);
    return true;
}
```

### Get Position Details by Ticket

```mql5
void PrintPositionDetails(ulong ticket)
{
    //--- Select position by ticket
    if(!PositionSelectByTicket(ticket))
    {
        PrintFormat("Position #%I64u not found", ticket);
        return;
    }

    //--- Get all position properties
    string symbol     = PositionGetString(POSITION_SYMBOL);
    string comment    = PositionGetString(POSITION_COMMENT);
    ulong ticket2     = PositionGetInteger(POSITION_TICKET);
    long identifier   = PositionGetInteger(POSITION_IDENTIFIER);
    long type         = PositionGetInteger(POSITION_TYPE);
    long magic        = PositionGetInteger(POSITION_MAGIC);
    long reason       = PositionGetInteger(POSITION_REASON);
    datetime time     = (datetime)PositionGetInteger(POSITION_TIME);
    double volume     = PositionGetDouble(POSITION_VOLUME);
    double openPrice  = PositionGetDouble(POSITION_PRICE_OPEN);
    double sl         = PositionGetDouble(POSITION_SL);
    double tp         = PositionGetDouble(POSITION_TP);
    double currPrice  = PositionGetDouble(POSITION_PRICE_CURRENT);
    double swap       = PositionGetDouble(POSITION_SWAP);
    double profit     = PositionGetDouble(POSITION_PROFIT);

    int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

    PrintFormat("=== Position #%I64u ===", ticket);
    PrintFormat("Symbol:        %s", symbol);
    PrintFormat("Identifier:    %I64u", identifier);
    PrintFormat("Type:          %s", (type == POSITION_TYPE_BUY ? "BUY" : "SELL"));
    PrintFormat("Magic:         %d", magic);
    PrintFormat("Reason:        %d", reason);
    PrintFormat("Open Time:     %s", TimeToString(time));
    PrintFormat("Volume:        %.2f lots", volume);
    PrintFormat("Open Price:    %.*f", digits, openPrice);
    PrintFormat("Stop Loss:     %.*f", digits, sl);
    PrintFormat("Take Profit:   %.*f", digits, tp);
    PrintFormat("Current Price: %.*f", digits, currPrice);
    PrintFormat("Swap:          %.2f", swap);
    PrintFormat("Profit:        %.2f", profit);
    PrintFormat("Comment:       %s", comment);
}
```

### Check Position Profit/Loss

```mql5
double GetPositionProfit(ulong ticket)
{
    if(!PositionSelectByTicket(ticket))
    {
        PrintFormat("Failed to select position #%I64u", ticket);
        return 0;
    }

    return PositionGetDouble(POSITION_PROFIT);
}

void CheckPositionsProfit()
{
    int total = PositionsTotal();

    PrintFormat("=== Checking Profit for All Positions ===");

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        double profit = GetPositionProfit(ticket);

        string symbol = PositionGetString(POSITION_SYMBOL);
        PrintFormat("#%I64u %s | Profit: %.2f", ticket, symbol, profit);
    }
}
```

### Find Positions by Magic Number

```mql5
void FindPositionsByMagic(long targetMagic)
{
    int total = PositionsTotal();
    int count = 0;

    PrintFormat("=== Positions with Magic %d ===", targetMagic);

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        //--- Position is auto-selected by PositionGetTicket
        long magic = PositionGetInteger(POSITION_MAGIC);

        if(magic == targetMagic)
        {
            string symbol = PositionGetString(POSITION_SYMBOL);
            double profit = PositionGetDouble(POSITION_PROFIT);

            PrintFormat("#%I64u %s | Profit: %.2f", ticket, symbol, profit);
            count++;
        }
    }

    PrintFormat("Total: %d position(s) with magic %d", count, targetMagic);
}

void OnStart()
{
    #define MY_EA_MAGIC 123456
    FindPositionsByMagic(MY_EA_MAGIC);
}
```

### Trailing Stop Implementation

```mql5
void TrailingStopByTicket(ulong ticket, double trailDistance)
{
    //--- Select position
    if(!PositionSelectByTicket(ticket))
        return;

    //--- Get position details
    long type = PositionGetInteger(POSITION_TYPE);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentSL = PositionGetDouble(POSITION_SL);
    string symbol = PositionGetString(POSITION_SYMBOL);

    double currentPrice, newSL;

    if(type == POSITION_TYPE_BUY)
    {
        currentPrice = SymbolInfoDouble(symbol, SYMBOL_BID);
        newSL = currentPrice - trailDistance;

        //--- Only modify if new SL is higher
        if(newSL > currentSL)
        {
            ModifyPositionSLTP(ticket, newSL, PositionGetDouble(POSITION_TP));
        }
    }
    else  // SELL
    {
        currentPrice = SymbolInfoDouble(symbol, SYMBOL_ASK);
        newSL = currentPrice + trailDistance;

        //--- Only modify if new SL is lower
        if(newSL < currentSL || currentSL == 0)
        {
            ModifyPositionSLTP(ticket, newSL, PositionGetDouble(POSITION_TP));
        }
    }
}

void UpdateAllTrailingStops()
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        long magic = PositionGetInteger(POSITION_MAGIC);

        //--- Only trail my EA's positions
        if(magic == MY_EA_MAGIC)
        {
            TrailingStopByTicket(ticket, 50 * _Point);  // 50 pips
        }
    }
}
```

### Partial Close by Ticket

```mql5
bool PartialClosePosition(ulong ticket, double closeVolume)
{
    //--- Select position
    if(!PositionSelectByTicket(ticket))
    {
        PrintFormat("Position #%I64u not found", ticket);
        return false;
    }

    //--- Get current position data
    string symbol = PositionGetString(POSITION_SYMBOL);
    long type = PositionGetInteger(POSITION_TYPE);
    double currentVolume = PositionGetDouble(POSITION_VOLUME);

    //--- Validate volume
    if(closeVolume >= currentVolume)
    {
        PrintFormat("Close volume %.2f >= current volume %.2f. Use full close instead.",
                   closeVolume, currentVolume);
        return ClosePositionByTicket(ticket);
    }

    //--- Prepare trade request
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;
    request.position = ticket;
    request.symbol = symbol;
    request.volume = closeVolume;
    request.type = (type == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
    request.price = (type == POSITION_TYPE_BUY) ?
                    SymbolInfoDouble(symbol, SYMBOL_BID) :
                    SymbolInfoDouble(symbol, SYMBOL_ASK);
    request.deviation = 10;
    request.magic = PositionGetInteger(POSITION_MAGIC);

    //--- Send partial close request
    ResetLastError();
    if(!OrderSend(request, result))
    {
        PrintFormat("Failed to partially close position #%I64u. Error: %d",
                   ticket, GetLastError());
        return false;
    }

    PrintFormat("Position #%I64u partially closed: %.2f of %.2f lots",
               ticket, closeVolume, currentVolume);
    return true;
}
```

### Error Handling

```mql5
void SafePositionSelectByTicket(ulong ticket)
{
    ResetLastError();

    //--- Try to select position
    bool selected = PositionSelectByTicket(ticket);

    if(!selected)
    {
        int error = GetLastError();

        if(error == 0)
        {
            //--- No error, position just doesn't exist
            PrintFormat("Position #%I64u not found (no position with this ticket)", ticket);
        }
        else
        {
            //--- Actual error occurred
            PrintFormat("PositionSelectByTicket(%I64u) failed with error %d: %s",
                       ticket, error, ErrorDescription(error));
        }

        return;
    }

    //--- Position selected successfully
    string symbol = PositionGetString(POSITION_SYMBOL);
    PrintFormat("Position #%I64u on %s selected successfully", ticket, symbol);
}
```

## Best Practices

1. **Always verify selection succeeded**
   ```mql5
   if(!PositionSelectByTicket(ticket))
   {
       Print("Selection failed");
       return;
   }
   ```

2. **Use for precise position targeting in Hedging Mode**
   ```mql5
   //--- In hedging mode with multiple EURUSD positions
   ulong specificTicket = 123456;
   PositionSelectByTicket(specificTicket);  // Selects exact position
   ```

3. **Store tickets for position tracking**
   ```mql5
   //--- When opening position
   ulong positionTicket = result.order;

   //--- Later access
   PositionSelectByTicket(positionTicket);
   double profit = PositionGetDouble(POSITION_PROFIT);
   ```

4. **Combine with error handling**
   ```mql5
   ResetLastError();
   if(!PositionSelectByTicket(ticket))
   {
       int error = GetLastError();
       //--- Handle error...
   }
   ```

5. **Select immediately before operations**
   ```mql5
   //--- Good: Fresh data
   PositionSelectByTicket(ticket);
   double profit = PositionGetDouble(POSITION_PROFIT);

   //--- Bad: Stale data if time passed
   PositionSelectByTicket(ticket);
   //--- ... some time passes ...
   double profit = PositionGetDouble(POSITION_PROFIT);  // May be stale!
   ```

## Related Functions

- [PositionSelect()](positionselect.md) - Select position by symbol
- [PositionGetTicket()](positiongetticket.md) - Get ticket by index and auto-select
- [PositionGetSymbol()](positiongetsymbol.md) - Get symbol and auto-select
- [PositionsTotal()](positionstotal.md) - Get total number of positions
- [PositionGetDouble()](positiongetdouble.md) - Get double properties
- [PositionGetInteger()](positiongetinteger.md) - Get integer properties
- [PositionGetString()](positiongetstring.md) - Get string properties
- [OrderSend()](ordersend.md) - Send trade requests

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [Account Margin Modes](https://www.mql5.com/en/docs/constants/tradingconstants/enum_account_margin_mode)
- [MqlTradeRequest](https://www.mql5.com/en/docs/constants/structures/mqltraderequest)
