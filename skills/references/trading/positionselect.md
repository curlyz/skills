# PositionSelect

Chooses an open position for further working with it. Returns `true` if successful, `false` otherwise. Call `GetLastError()` to obtain error details.

## Function Signature

```mql5
bool PositionSelect(
    string  symbol     // Symbol name
);
```

## Parameters

| Parameter | Type | Direction | Description |
|-----------|------|-----------|-------------|
| `symbol` | `string` | [in] | Name of the financial security (e.g., "EURUSD", "GBPUSD") |

## Return Value

Returns `true` if the position is successfully selected.
Returns `false` if selection fails.

## Important Notes

### Position Mode Differences

**Netting Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_NETTING` and `ACCOUNT_MARGIN_MODE_EXCHANGE`):
- Only one position can exist for a symbol at any moment
- The position is a result of one or more deals
- Do not confuse positions with pending orders

**Hedging Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_HEDGING`):
- Multiple positions can be open for one symbol
- In this case, `PositionSelect()` will select the position with the **lowest ticket number**

### Data Caching Behavior

`PositionSelect()` copies data about a position into the program environment. Further calls to:
- `PositionGetDouble()`
- `PositionGetInteger()`
- `PositionGetString()`

...return the previously copied data. This means:
- The position itself may no longer exist
- Or its volume, direction, etc. may have changed
- But data of this position can still be obtained from the cached copy

**Recommendation**: Call `PositionSelect()` right before accessing position properties to ensure fresh data.

## Code Examples

### Basic Usage

```mql5
#define SYMBOL_NAME "EURUSD"

//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    //--- Select a position on the specified symbol
    if(!PositionSelect(SYMBOL_NAME))
    {
        PrintFormat("PositionSelect(%s) failed. Error %d",
                   SYMBOL_NAME, GetLastError());
        return;
    }

    //--- If a position is selected, we can obtain its data using PositionGetDouble(), PositionGetInteger() and PositionGetString()
    //--- Get the selected position ticket
    ResetLastError();
    long ticket = PositionGetInteger(POSITION_TICKET);
    if(ticket == 0)
    {
        PrintFormat("Failed to get %s position ticket. Error %d",
                   SYMBOL_NAME, GetLastError());
        return;
    }

    //--- If a ticket is successfully received, print the selected position symbol and ticket in the journal
    PrintFormat("The position that is selected on the %s symbol has ticket %I64d",
               SYMBOL_NAME, ticket);
    /*
    result:
    The position that is selected on the EURUSD symbol has ticket 2810846623
    */
}
```

### Check and Select Current Symbol Position

```mql5
void CheckCurrentSymbolPosition()
{
    //--- Try to select position on current symbol
    if(PositionSelect(_Symbol))
    {
        //--- Get position properties
        ulong ticket = PositionGetInteger(POSITION_TICKET);
        long type = PositionGetInteger(POSITION_TYPE);
        double volume = PositionGetDouble(POSITION_VOLUME);
        double profit = PositionGetDouble(POSITION_PROFIT);

        PrintFormat("Position found on %s", _Symbol);
        PrintFormat("  Ticket: %I64u", ticket);
        PrintFormat("  Type: %s", (type == POSITION_TYPE_BUY ? "BUY" : "SELL"));
        PrintFormat("  Volume: %.2f lots", volume);
        PrintFormat("  Profit: %.2f", profit);
    }
    else
    {
        PrintFormat("No position on %s", _Symbol);
    }
}
```

### Select Symbol and Get All Properties

```mql5
void GetFullPositionInfo(string symbolName)
{
    //--- Clear last error
    ResetLastError();

    //--- Select position
    if(!PositionSelect(symbolName))
    {
        PrintFormat("No position found for %s. Error %d",
                   symbolName, GetLastError());
        return;
    }

    PrintFormat("=== Position Info: %s ===", symbolName);

    //--- Integer properties
    ulong ticket = PositionGetInteger(POSITION_TICKET);
    long type = PositionGetInteger(POSITION_TYPE);
    long magic = PositionGetInteger(POSITION_MAGIC);
    long reason = PositionGetInteger(POSITION_REASON);
    datetime time = (datetime)PositionGetInteger(POSITION_TIME);

    //--- Double properties
    double volume = PositionGetDouble(POSITION_VOLUME);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double sl = PositionGetDouble(POSITION_SL);
    double tp = PositionGetDouble(POSITION_TP);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    double profit = PositionGetDouble(POSITION_PROFIT);

    //--- String properties
    string comment = PositionGetString(POSITION_COMMENT);

    //--- Display
    PrintFormat("Ticket:        %I64u", ticket);
    PrintFormat("Type:          %s", (type == POSITION_TYPE_BUY ? "BUY" : "SELL"));
    PrintFormat("Magic:         %d", magic);
    PrintFormat("Reason:        %d", reason);
    PrintFormat("Open Time:     %s", TimeToString(time));
    PrintFormat("Volume:        %.2f lots", volume);
    PrintFormat("Open Price:    %.5f", openPrice);
    PrintFormat("Stop Loss:     %.5f", sl);
    PrintFormat("Take Profit:   %.5f", tp);
    PrintFormat("Current Price: %.5f", currentPrice);
    PrintFormat("Profit:        %.2f", profit);
    PrintFormat("Comment:       %s", comment);
}
```

### Error Handling

```mql5
void SafePositionSelect(string symbolName)
{
    ResetLastError();

    //--- Try to select position
    bool selected = PositionSelect(symbolName);

    if(!selected)
    {
        int error = GetLastError();

        if(error == 0)
        {
            //--- No error, just no position
            PrintFormat("No position found for %s", symbolName);
        }
        else
        {
            //--- Actual error occurred
            PrintFormat("PositionSelect(%s) failed with error %d: %s",
                       symbolName, error, ErrorDescription(error));
        }

        return;
    }

    //--- Position selected successfully
    PrintFormat("Position on %s selected successfully", symbolName);

    //--- Get position ticket
    ulong ticket = PositionGetInteger(POSITION_TICKET);
    if(ticket > 0)
    {
        PrintFormat("Position ticket: %I64u", ticket);
    }
}
```

### Multiple Symbol Checks

```mql5
void CheckMultipleSymbols()
{
    string symbols[] = {"EURUSD", "GBPUSD", "USDJPY", "XAUUSD"};

    for(int i = 0; i < ArraySize(symbols); i++)
    {
        if(PositionSelect(symbols[i]))
        {
            ulong ticket = PositionGetInteger(POSITION_TICKET);
            double profit = PositionGetDouble(POSITION_PROFIT);

            PrintFormat("%s: Position #%I64u | Profit: %.2f",
                       symbols[i], ticket, profit);
        }
        else
        {
            PrintFormat("%s: No position", symbols[i]);
        }
    }
}
```

### Select and Modify Position

```mql5
bool ModifyPositionStopLoss(string symbolName, double newSL)
{
    //--- Select position
    if(!PositionSelect(symbolName))
    {
        PrintFormat("Failed to select position for %s", symbolName);
        return false;
    }

    //--- Get current position data
    ulong ticket = PositionGetInteger(POSITION_TICKET);
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);

    //--- Check if SL actually needs to be changed
    if(MathAbs(currentSL - newSL) < _Point)
    {
        Print("Stop Loss already at target level");
        return true;
    }

    //--- Prepare trade request
    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_SLTP;
    request.position = ticket;
    request.symbol = symbolName;
    request.sl = newSL;
    request.tp = currentTP;

    //--- Send request
    ResetLastError();
    if(!OrderSend(request, result))
    {
        PrintFormat("Failed to modify SL. Error: %d", GetLastError());
        return false;
    }

    PrintFormat("Position #%I64u SL modified: %.5f -> %.5f",
               ticket, currentSL, newSL);
    return true;
}
```

### Hedging Mode - Select All Positions by Symbol

```mql5
void SelectAllPositionsBySymbol(string symbolName)
{
    int total = PositionsTotal();
    int count = 0;

    PrintFormat("=== All positions on %s ===", symbolName);

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);

        if(symbol == symbolName)
        {
            //--- Position is already selected by PositionGetSymbol
            ulong ticket = PositionGetInteger(POSITION_TICKET);
            double volume = PositionGetDouble(POSITION_VOLUME);
            double profit = PositionGetDouble(POSITION_PROFIT);

            PrintFormat("#%I64u | Vol: %.2f | Profit: %.2f",
                       ticket, volume, profit);
            count++;
        }
    }

    if(count == 0)
    {
        PrintFormat("No positions found for %s", symbolName);
    }
    else
    {
        PrintFormat("Total: %d position(s)", count);
    }
}
```

### Check Position Magic Number

```mql5
bool IsMyExpertPosition(string symbolName, long myMagic)
{
    if(!PositionSelect(symbolName))
    {
        return false;  // No position
    }

    long magic = PositionGetInteger(POSITION_MAGIC);

    return (magic == myMagic);
}

void OnStart()
{
    #define MY_EA_MAGIC 123456

    if(IsMyExpertPosition(_Symbol, MY_EA_MAGIC))
    {
        Print("This is my EA's position");
    }
    else
    {
        Print("Not my EA's position");
    }
}
```

### Get Position Age

```mql5
void GetPositionAge(string symbolName)
{
    if(!PositionSelect(symbolName))
    {
        PrintFormat("No position for %s", symbolName);
        return;
    }

    //--- Get open time
    datetime openTime = (datetime)PositionGetInteger(POSITION_TIME);
    datetime currentTime = TimeCurrent();

    //--- Calculate age
    int ageSeconds = (int)(currentTime - openTime);
    int ageMinutes = ageSeconds / 60;
    int ageHours = ageMinutes / 60;
    int ageDays = ageHours / 24;

    PrintFormat("Position age: %d days, %d hours, %d minutes",
               ageDays, ageHours % 24, ageMinutes % 60);
}
```

## Best Practices

1. **Always check return value**
   ```mql5
   if(!PositionSelect(symbol))
   {
       Print("Selection failed");
       return;
   }
   ```

2. **Call GetLastError() on failure**
   ```mql5
   if(!PositionSelect(symbol))
   {
       int error = GetLastError();
       PrintFormat("Error %d", error);
   }
   ```

3. **Select immediately before accessing properties**
   ```mql5
   //--- Good: Fresh data
   PositionSelect(symbol);
   double profit = PositionGetDouble(POSITION_PROFIT);

   //--- Bad: Stale data if time passed
   PositionSelect(symbol);
   //--- ... some time passes ...
   double profit = PositionGetDouble(POSITION_PROFIT);  // May be stale!
   ```

4. **For hedging mode, use PositionGetTicket() instead**
   ```mql5
   //--- Better for hedging - works with multiple positions per symbol
   for(int i = 0; i < PositionsTotal(); i++)
   {
       ulong ticket = PositionGetTicket(i);
       string symbol = PositionGetString(POSITION_SYMBOL);
       if(symbol == targetSymbol)
       {
           //--- Process specific position...
       }
   }
   ```

5. **ResetLastError() before calls**
   ```mql5
   ResetLastError();
   if(!PositionSelect(symbol))
   {
       int error = GetLastError();
       //--- Handle error...
   }
   ```

## Related Functions

- [PositionSelectByTicket()](positionselectbyticket.md) - Select position by ticket
- [PositionGetSymbol()](positiongetsymbol.md) - Get symbol and auto-select
- [PositionGetTicket()](positiongetticket.md) - Get ticket and auto-select
- [PositionsTotal()](positionstotal.md) - Get total number of positions
- [PositionGetDouble()](positiongetdouble.md) - Get double properties
- [PositionGetInteger()](positiongetinteger.md) - Get integer properties
- [PositionGetString()](positiongetstring.md) - Get string properties

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [Account Margin Modes](https://www.mql5.com/en/docs/constants/tradingconstants/enum_account_margin_mode)
- [OrderSend()](ordersend.md) - Send trade requests
