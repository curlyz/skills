# PositionGetDouble

Returns the requested property of an open position. The position property must be of the `double` type. The position must be pre-selected using `PositionGetSymbol()` or `PositionSelect()`.

## Function Signature

Two variants are available:

### Variant 1: Immediately Returns Value

```mql5
double PositionGetDouble(
    ENUM_POSITION_PROPERTY_DOUBLE  property_id     // Position property identifier
);
```

### Variant 2: Returns Success Status

```mql5
bool PositionGetDouble(
    ENUM_POSITION_PROPERTY_DOUBLE  property_id,    // Position property identifier
    double&                        double_var      // Variable to receive the value
);
```

## Parameters

| Parameter | Type | Direction | Description |
|-----------|------|-----------|-------------|
| `property_id` | `ENUM_POSITION_PROPERTY_DOUBLE` | [in] | Identifier of the position property |
| `double_var` | `double&` | [out] | Variable of `double` type to accept the property value |

## Return Value

**Variant 1**: Returns the property value as `double`. Returns 0.0 if the function fails.

**Variant 2**: Returns `true` if successful, `false` otherwise. If successful, the value is placed in the `double_var` variable.

## Position Properties (Double)

| Property | Type | Description |
|----------|------|-------------|
| `POSITION_VOLUME` | double | Position volume (lots) |
| `POSITION_PRICE_OPEN` | double | Position open price |
| `POSITION_SL` | double | Stop Loss level |
| `POSITION_TP` | double | Take Profit level |
| `POSITION_PRICE_CURRENT` | double | Current price of the position symbol |
| `POSITION_SWAP` | double | Cumulative swap |
| `POSITION_PROFIT` | double | Current profit |

## Code Examples

### Basic Usage - Get All Double Properties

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
        //--- Get position ticket (automatically selects the position)
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        //--- Get position type and display header
        string type = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY ? "Buy" : "Sell");
        PrintFormat("Double properties of position %s #%I64u:", type, ticket);

        //--- Print all double properties
        PositionPropertiesDoublePrint(15);
    }
}

//+------------------------------------------------------------------+
//| Display double properties of selected position                   |
//+------------------------------------------------------------------+
void PositionPropertiesDoublePrint(const uint header_width = 0)
{
    uint   w = 0;
    string header = "";
    double value = 0;

    //--- Get account currency, symbol, and digits
    string currency = AccountInfoString(ACCOUNT_CURRENCY);
    string symbol   = PositionGetString(POSITION_SYMBOL);
    int    digits   = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

    //--- Volume
    header = "Volume:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetDouble(POSITION_VOLUME, value))
        return;
    PrintFormat("%-*s%-.2f", w, header, value);

    //--- Open price
    header = "Price open:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetDouble(POSITION_PRICE_OPEN, value))
        return;
    PrintFormat("%-*s%-.*f", w, header, digits, value);

    //--- Stop Loss
    header = "StopLoss:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetDouble(POSITION_SL, value))
        return;
    PrintFormat("%-*s%-.*f", w, header, digits, value);

    //--- Take Profit
    header = "TakeProfit:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetDouble(POSITION_TP, value))
        return;
    PrintFormat("%-*s%-.*f", w, header, digits, value);

    //--- Current price
    header = "Price current:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetDouble(POSITION_PRICE_CURRENT, value))
        return;
    PrintFormat("%-*s%-.*f", w, header, digits, value);

    //--- Swap
    header = "Swap:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetDouble(POSITION_SWAP, value))
        return;
    PrintFormat("%-*s%-.2f", w, header, value);

    //--- Profit
    header = "Profit:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetDouble(POSITION_PROFIT, value))
        return;
    PrintFormat("%-*s%-.2f %s", w, header, value, currency);
}

/*
result:
Double properties of an open position Buy #2807075208:
Volume:        1.00
Price open:    1.10516
StopLoss:      0.00000
TakeProfit:    0.00000
Price current: 1.10518
Swap:          0.00
Profit:        2.00 USD
*/
```

### Get Position Volume

```mql5
double GetPositionVolume(string symbolName)
{
    //--- Select the position
    if(!PositionSelect(symbolName))
    {
        PrintFormat("Failed to select position for %s", symbolName);
        return 0.0;
    }

    //--- Get volume
    double volume = PositionGetDouble(POSITION_VOLUME);

    //--- Check for errors
    if(volume == 0.0)
    {
        int error = GetLastError();
        if(error != 0)
            PrintFormat("Error getting volume: %d", error);
    }

    return volume;
}

void OnStart()
{
    double volume = GetPositionVolume(_Symbol);
    PrintFormat("Position volume: %.2f lots", volume);
}
```

### Calculate Position P/L

```mql5
void CalculatePositionPL()
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        //--- Get profit and swap
        double profit = PositionGetDouble(POSITION_PROFIT);
        double swap   = PositionGetDouble(POSITION_SWAP);

        //--- Calculate net profit
        double netProfit = profit + swap;

        //--- Get position info
        string symbol = PositionGetString(POSITION_SYMBOL);
        long type = PositionGetInteger(POSITION_TYPE);

        PrintFormat("%s %s #%I64u | Profit: %.2f | Swap: %.2f | Net: %.2f",
                   symbol,
                   (type == POSITION_TYPE_BUY ? "BUY" : "SELL"),
                   ticket, profit, swap, netProfit);
    }
}
```

### Check Stop Loss / Take Profit

```mql5
bool PositionHasProtectionLevels(string symbolName)
{
    if(!PositionSelect(symbolName))
        return false;

    double sl = PositionGetDouble(POSITION_SL);
    double tp = PositionGetDouble(POSITION_TP);

    //--- Check if SL or TP is set (non-zero)
    return (sl > 0 || tp > 0);
}

void SetProtectionLevelsIfMissing()
{
    if(PositionSelect(_Symbol))
    {
        double sl = PositionGetDouble(POSITION_SL);
        double tp = PositionGetDouble(POSITION_TP);

        if(sl == 0 && tp == 0)
        {
            Print("Position has no protection levels!");
            //--- Add logic to set SL/TP here
        }
    }
}
```

### Using Variant 2 (Return Status)

```mql5
void SafeGetDoubleProperties()
{
    if(PositionSelect(_Symbol))
    {
        double volume, profit;
        bool success;

        success = PositionGetDouble(POSITION_VOLUME, volume);
        if(success)
        {
            PrintFormat("Volume: %.2f", volume);
        }
        else
        {
            Print("Failed to get volume");
        }

        success = PositionGetDouble(POSITION_PROFIT, profit);
        if(success)
        {
            PrintFormat("Profit: %.2f", profit);
        }
        else
        {
            Print("Failed to get profit");
        }
    }
}
```

## Error Handling

```mql5
void GetDoublePropertyWithErrorCheck()
{
    if(PositionSelect(_Symbol))
    {
        ResetLastError();
        double profit = PositionGetDouble(POSITION_PROFIT);

        //--- Check for error
        int error = GetLastError();
        if(error != 0)
        {
            PrintFormat("PositionGetDouble failed with error %d", error);
            return;
        }

        PrintFormat("Position profit: %.2f", profit);
    }
}
```

## Best Practices

1. **Always select a position first**
   ```mql5
   //--- Wrong
   double profit = PositionGetDouble(POSITION_PROFIT);  // Not selected!

   //--- Correct
   if(PositionSelect(symbol))
       double profit = PositionGetDouble(POSITION_PROFIT);
   ```

2. **Check return values for critical operations**
   ```mql5
   double volume = PositionGetDouble(POSITION_VOLUME);
   if(volume <= 0)
   {
       Print("Invalid volume");
       return;
   }
   ```

3. **Use Variant 2 for better error handling**
   ```mql5
   double value;
   if(PositionGetDouble(POSITION_PROFIT, value))
   {
       //--- Use value
   }
   ```

4. **Handle zero values correctly**
   - Zero can mean "no value set" (SL/TP)
   - Or it can be an actual value (volume/profit)
   - Use GetLastError() to distinguish

5. **Combine with other property getters**
   ```mql5
   ulong   ticket = PositionGetInteger(POSITION_TICKET);
   string  symbol = PositionGetString(POSITION_SYMBOL);
   double  profit = PositionGetDouble(POSITION_PROFIT);
   ```

## Related Functions

- [PositionGetInteger()](positiongetinteger.md) - Get integer properties
- [PositionGetString()](positiongetstring.md) - Get string properties
- [PositionSelect()](positionselect.md) - Select position by symbol
- [PositionGetSymbol()](positiongetsymbol.md) - Get symbol and auto-select
- [PositionGetTicket()](positiongetticket.md) - Get ticket and auto-select

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [ENUM_POSITION_PROPERTY_DOUBLE](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
