# PositionGetSymbol

Returns the symbol corresponding to the open position and **automatically selects the position** for further working with it using `PositionGetDouble()`, `PositionGetInteger()`, and `PositionGetString()`.

## Function Signature

```mql5
string PositionGetSymbol(
    int  index     // Position index in list
);
```

## Parameters

| Parameter | Type | Direction | Description |
|-----------|------|-----------|-------------|
| `index` | `int` | [in] | Index of the position in the list of open positions (starts from 0) |

## Return Value

Returns the symbol name as `string` if successful.
Returns an empty string `""` if the function fails.

## Important Notes

### Auto-Selection Behavior

When `PositionGetSymbol()` is called successfully:
- The position at the specified index is **automatically selected**
- You can immediately call `PositionGetDouble()`, `PositionGetInteger()`, `PositionGetString()`
- No need to call `PositionSelect()` separately

### Position Mode Differences

**Netting Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_NETTING` and `ACCOUNT_MARGIN_MODE_EXCHANGE`):
- Only one position can exist per symbol
- The position is a result of one or more deals

**Hedging Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_HEDGING`):
- Multiple positions can be open for one symbol
- Each position appears separately in the list

## Code Examples

### Basic Usage

```mql5
//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    //--- Get the number of open positions on the account
    int total = PositionsTotal();
    for(int i = 0; i < total; i++)
    {
        //--- Get position symbol by index
        ResetLastError();
        string symbol = PositionGetSymbol(i);

        //--- If symbol is successfully received, the position is automatically selected
        //--- and we can obtain its properties using PositionGetDouble, PositionGetInteger and PositionGetString
        if(symbol != "")
        {
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            PrintFormat("Position symbol at index %d: %s, position type: %s",
                       i, symbol, StringSubstr(EnumToString(type), 14));
        }
        else
        {
            PrintFormat("PositionGetSymbol(%d) failed. Error %d", i, GetLastError());
            continue;
        }
    }
    /*
    result:
    Position symbol at index 0: GBPUSD, position type: SELL
    Position symbol at index 1: EURUSD, position type: BUY
    */
}
```

### Get Symbol and Position Details

```mql5
void GetSymbolPositionDetails(int index)
{
    //--- Get symbol (automatically selects position)
    string symbol = PositionGetSymbol(index);

    if(symbol == "")
    {
        PrintFormat("Failed to get symbol at index %d", index);
        return;
    }

    //--- Position is now selected, get properties
    ulong ticket = PositionGetInteger(POSITION_TICKET);
    long type = PositionGetInteger(POSITION_TYPE);
    double volume = PositionGetDouble(POSITION_VOLUME);
    double profit = PositionGetDouble(POSITION_PROFIT);

    PrintFormat("Position #%I64u: %s %s %.2f lots | Profit: %.2f",
               ticket,
               symbol,
               (type == POSITION_TYPE_BUY ? "BUY" : "SELL"),
               volume,
               profit);
}

void ListAllPositions()
{
    int total = PositionsTotal();

    PrintFormat("=== Total Positions: %d ===", total);

    for(int i = 0; i < total; i++)
    {
        GetSymbolPositionDetails(i);
    }
}
```

### Check if Symbol Has Open Position

```mql5
bool HasOpenPosition(string symbolName)
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        //--- PositionGetSymbol auto-selects the position
        string symbol = PositionGetSymbol(i);

        if(symbol == symbolName)
            return true;
    }

    return false;
}

void CheckSymbolPositions()
{
    string symbols[] = {"EURUSD", "GBPUSD", "USDJPY"};

    for(int i = 0; i < ArraySize(symbols); i++)
    {
        if(HasOpenPosition(symbols[i]))
            PrintFormat("%s: Has open position", symbols[i]);
        else
            PrintFormat("%s: No open position", symbols[i]);
    }
}
```

### Find Position Index by Symbol

```mql5
int FindPositionIndexBySymbol(string symbolName)
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);

        if(symbol == symbolName)
            return i;
    }

    return -1;  // Not found
}

void SelectAndModifyPosition()
{
    string symbol = _Symbol;
    int index = FindPositionIndexBySymbol(symbol);

    if(index >= 0)
    {
        //--- Position is now auto-selected
        ulong ticket = PositionGetInteger(POSITION_TICKET);
        PrintFormat("Found position at index %d, ticket: %I64u", index, ticket);

        //--- Now you can modify it...
    }
    else
    {
        PrintFormat("No position found for %s", symbol);
    }
}
```

### Get All Unique Symbols with Positions

```mql5
void GetSymbolsWithPositions()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    string symbols[];
    ArrayResize(symbols, total);
    int count = 0;

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);

        //--- Check if already in list
        bool found = false;
        for(int j = 0; j < count; j++)
        {
            if(symbols[j] == symbol)
            {
                found = true;
                break;
            }
        }

        if(!found)
        {
            symbols[count] = symbol;
            count++;
        }
    }

    //--- Resize to actual count
    ArrayResize(symbols, count);

    PrintFormat("Symbols with open positions: %d", count);
    for(int i = 0; i < count; i++)
    {
        PrintFormat("[%d] %s", i, symbols[i]);
    }
}
```

### Aggregate Positions by Symbol

```mql5
void AggregatePositionsBySymbol()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    //--- Use array to track processed symbols
    string processedSymbols[];

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);

        //--- Skip if already processed
        bool alreadyProcessed = false;
        for(int j = 0; j < ArraySize(processedSymbols); j++)
        {
            if(processedSymbols[j] == symbol)
            {
                alreadyProcessed = true;
                break;
            }
        }

        if(alreadyProcessed)
            continue;

        //--- Add to processed list
        int size = ArraySize(processedSymbols);
        ArrayResize(processedSymbols, size + 1);
        processedSymbols[size] = symbol;

        //--- Calculate total for this symbol
        double totalVolume = 0;
        double totalProfit = 0;
        int positionCount = 0;

        for(int j = 0; j < total; j++)
        {
            string checkSymbol = PositionGetSymbol(j);
            if(checkSymbol == symbol)
            {
                totalVolume += PositionGetDouble(POSITION_VOLUME);
                totalProfit += PositionGetDouble(POSITION_PROFIT);
                positionCount++;
            }
        }

        PrintFormat("%s: %d positions, Total Volume: %.2f, Total Profit: %.2f",
                   symbol, positionCount, totalVolume, totalProfit);
    }
}
```

### Error Handling

```mql5
void SafePositionSymbolAccess(int index)
{
    //--- Check bounds first
    int total = PositionsTotal();
    if(index >= total)
    {
        PrintFormat("Index %d out of bounds (total: %d)", index, total);
        return;
    }

    //--- Get symbol
    ResetLastError();
    string symbol = PositionGetSymbol(index);

    if(symbol == "")
    {
        int error = GetLastError();
        PrintFormat("PositionGetSymbol(%d) failed with error %d", index, error);
        return;
    }

    //--- Now position is selected, get properties
    ulong ticket = PositionGetInteger(POSITION_TICKET);
    if(ticket == 0)
    {
        Print("Failed to get ticket after successful symbol selection");
        return;
    }

    PrintFormat("Successfully selected position #%I64u on %s", ticket, symbol);
}
```

## Best Practices

1. **Always check return value**
   ```mql5
   string symbol = PositionGetSymbol(i);
   if(symbol == "") continue;  // Skip failed selection
   ```

2. **Use with PositionsTotal() for iteration**
   ```mql5
   for(int i = 0; i < PositionsTotal(); i++)
   {
       string symbol = PositionGetSymbol(i);
       //--- Process position...
   }
   ```

3. **No need to call PositionSelect() separately**
   ```mql5
   //--- Not needed - PositionGetSymbol auto-selects
   string symbol = PositionGetSymbol(i);
   // PositionSelect(symbol);  // <- Redundant!

   //--- Direct access works immediately
   ulong ticket = PositionGetInteger(POSITION_TICKET);
   ```

4. **Handle netting vs hedging modes**
   - Netting: One position per symbol
   - Hedging: Multiple positions possible per symbol

5. **Reset last error before calls**
   ```mql5
   ResetLastError();
   string symbol = PositionGetSymbol(i);
   if(symbol == "")
       PrintFormat("Error: %d", GetLastError());
   ```

## Related Functions

- [PositionsTotal()](positionstotal.md) - Get total number of open positions
- [PositionSelect()](positionselect.md) - Select position by symbol
- [PositionGetTicket()](positiongetticket.md) - Get ticket and auto-select
- [PositionGetDouble()](positiongetdouble.md) - Get double properties
- [PositionGetInteger()](positiongetinteger.md) - Get integer properties
- [PositionGetString()](positiongetstring.md) - Get string properties

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [Account Margin Modes](https://www.mql5.com/en/docs/constants/tradingconstants/enum_account_margin_mode)
