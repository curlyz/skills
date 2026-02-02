# PositionsTotal

Returns the number of open positions on the account.

## Function Signature

```mql5
int PositionsTotal();
```

## Return Value

Returns the total number of open positions as an `int` value.

## Important Notes

### Position Mode Differences

**Netting Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_NETTING` and `ACCOUNT_MARGIN_MODE_EXCHANGE`):
- Only one position can exist per symbol at any moment
- The position is a result of one or more deals
- Do not confuse positions with pending orders displayed on the Trading tab

**Hedging Mode** (`ACCOUNT_MARGIN_MODE_RETAIL_HEDGING`):
- Multiple positions can be open for one symbol
- Each position is independent

## Code Examples

### Basic Usage

```mql5
//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    //--- get and print the number of open positions on the account in the journal
    int total = PositionsTotal();
    Print("Number of open positions on account: ", total);

    /*
    result:
    Number of open positions on account: 2
    */
}
```

### Iterating Through All Positions

```mql5
void IterateAllPositions()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    PrintFormat("Total open positions: %d", total);

    for(int i = 0; i < total; i++)
    {
        //--- get position symbol by index (automatically selects position)
        string symbol = PositionGetSymbol(i);

        if(symbol != "")
        {
            //--- get position type
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            long ticket = PositionGetInteger(POSITION_TICKET);
            double volume = PositionGetDouble(POSITION_VOLUME);
            double profit = PositionGetDouble(POSITION_PROFIT);

            PrintFormat("[%d] %s %s #%I64d | Vol: %.2f | Profit: %.2f",
                       i, symbol,
                       (type == POSITION_TYPE_BUY ? "BUY" : "SELL"),
                       ticket, volume, profit);
        }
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
        if(PositionGetSymbol(i) == symbolName)
            return true;
    }

    return false;
}

// Usage example
void OnStart()
{
    string symbol = _Symbol;

    if(HasOpenPosition(symbol))
        PrintFormat("Symbol %s has open position(s)", symbol);
    else
        PrintFormat("No open positions for %s", symbol);
}
```

### Count Positions by Type

```mql5
void CountPositionsByType()
{
    int total = PositionsTotal();
    int buyCount = 0;
    int sellCount = 0;
    double buyVolume = 0;
    double sellVolume = 0;

    for(int i = 0; i < total; i++)
    {
        if(PositionGetTicket(i) > 0)
        {
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            double volume = PositionGetDouble(POSITION_VOLUME);

            if(type == POSITION_TYPE_BUY)
            {
                buyCount++;
                buyVolume += volume;
            }
            else if(type == POSITION_TYPE_SELL)
            {
                sellCount++;
                sellVolume += volume;
            }
        }
    }

    PrintFormat("BUY positions: %d | Total volume: %.2f", buyCount, buyVolume);
    PrintFormat("SELL positions: %d | Total volume: %.2f", sellCount, sellVolume);
}
```

## Error Handling

`PositionsTotal()` does not generate errors. It returns 0 if no positions are open.

```mql5
void SafePositionCheck()
{
    int total = PositionsTotal();

    switch(total)
    {
        case 0:
            Print("Account has no open positions");
            break;
        case 1:
            Print("Account has 1 open position");
            break;
        default:
            PrintFormat("Account has %d open positions", total);
            break;
    }
}
```

## Best Practices

1. **Always check return value before iteration**
   ```mql5
   int total = PositionsTotal();
   if(total == 0) return;  // No positions to process
   ```

2. **Use with PositionGetSymbol() or PositionGetTicket() for selection**
   - These functions automatically select the position for further queries
   - No need to call PositionSelect() separately

3. **Position index can change**
   - Position list order may change during execution
   - Always get the current count before each iteration
   - Don't cache position indices

4. **Combine with error handling**
   ```mql5
   for(int i = 0; i < PositionsTotal(); i++)
   {
       string symbol = PositionGetSymbol(i);
       if(symbol == "") continue;  // Skip if selection failed
       // Process position...
   }
   ```

## Related Functions

- [PositionGetSymbol()](positiongetsymbol.md) - Get symbol and auto-select position
- [PositionGetTicket()](positiongetticket.md) - Get ticket and auto-select position
- [PositionSelect()](positionselect.md) - Select position by symbol
- [PositionSelectByTicket()](positionselectbyticket.md) - Select position by ticket
- [PositionGetDouble()](positiongetdouble.md) - Get double properties
- [PositionGetInteger()](positiongetinteger.md) - Get integer properties
- [PositionGetString()](positiongetstring.md) - Get string properties

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [Account Margin Modes](https://www.mql5.com/en/docs/constants/tradingconstants/enum_account_margin_mode)
