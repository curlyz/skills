# PositionGetString

Returns the requested property of an open position. The position property must be of the `string` type. The position must be pre-selected using `PositionGetSymbol()` or `PositionSelect()`.

## Function Signature

Two variants are available:

### Variant 1: Immediately Returns Value

```mql5
string PositionGetString(
    ENUM_POSITION_PROPERTY_STRING  property_id     // Position property identifier
);
```

### Variant 2: Returns Success Status

```mql5
bool PositionGetString(
    ENUM_POSITION_PROPERTY_STRING  property_id,    // Position property identifier
    string&                        string_var      // Variable to receive the value
);
```

## Parameters

| Parameter | Type | Direction | Description |
|-----------|------|-----------|-------------|
| `property_id` | `ENUM_POSITION_PROPERTY_STRING` | [in] | Identifier of the position property |
| `string_var` | `string&` | [out] | Variable of `string` type to accept the property value |

## Return Value

**Variant 1**: Returns the property value as `string`. Returns empty string `""` if the function fails.

**Variant 2**: Returns `true` if successful, `false` otherwise. If successful, the value is placed in the `string_var` variable.

## Position Properties (String)

| Property | Type | Description |
|----------|------|-------------|
| `POSITION_SYMBOL` | string | Symbol of the position (e.g., "EURUSD", "GBPUSD") |
| `POSITION_COMMENT` | string | Position comment (set when opening/modifying position) |
| `POSITION_EXTERNAL_ID` | string | Position identifier in an external trading system (e.g., on an Exchange) |

## Code Examples

### Basic Usage - Get All String Properties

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
        PrintFormat("String properties of position %s #%I64u:", type, ticket);

        //--- Print all string properties
        PositionPropertiesStringPrint(15);
    }
}

//+------------------------------------------------------------------+
//| Display string properties of selected position                   |
//+------------------------------------------------------------------+
void PositionPropertiesStringPrint(const uint header_width = 0)
{
    uint   w = 0;
    string header = "";
    string value = "";

    //--- Symbol
    header = "Symbol:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetString(POSITION_SYMBOL, value))
        return;
    PrintFormat("%-*s%-s", w, header, value);

    //--- Comment
    header = "Comment:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetString(POSITION_COMMENT, value))
        return;
    PrintFormat("%-*s%-s", w, header, value);

    //--- External ID
    header = "External ID:";
    w = (header_width == 0 ? header.Length() + 1 : header_width);
    if(!PositionGetString(POSITION_EXTERNAL_ID, value))
        return;
    PrintFormat("%-*s%-s", w, header, value);
}

/*
result:
String properties of an open position Buy #2810798881:
Symbol:        EURUSD
Comment:       Test PositionGetString
External ID:
*/
```

### Get Position Symbol

```mql5
string GetPositionSymbol(int index)
{
    //--- PositionGetSymbol automatically selects position
    string symbol = PositionGetSymbol(index);

    if(symbol == "")
    {
        PrintFormat("Failed to get symbol at index %d", index);
        return "";
    }

    return symbol;
}

void ListAllPositionSymbols()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    PrintFormat("Open positions: %d", total);
    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol != "")
        {
            long type = PositionGetInteger(POSITION_TYPE);
            PrintFormat("[%d] %s - %s", i, symbol,
                       (type == POSITION_TYPE_BUY ? "BUY" : "SELL"));
        }
    }
}
```

### Get Position Comment

```mql5
string GetPositionComment(string symbolName)
{
    if(!PositionSelect(symbolName))
    {
        PrintFormat("No position found for %s", symbolName);
        return "";
    }

    string comment = PositionGetString(POSITION_COMMENT);

    //--- Check for errors
    int error = GetLastError();
    if(error != 0)
    {
        PrintFormat("Error getting comment: %d", error);
        return "";
    }

    return comment;
}

void CheckPositionComment()
{
    string comment = GetPositionComment(_Symbol);

    if(comment == "")
        Print("Position has no comment");
    else
        PrintFormat("Position comment: %s", comment);
}
```

### Filter Positions by Comment

```mql5
bool HasPositionWithComment(string searchText)
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        string comment = PositionGetString(POSITION_COMMENT);

        if(StringFind(comment, searchText) >= 0)
            return true;
    }

    return false;
}

void CheckForSpecificPositions()
{
    //--- Check if there's a position with "scalp" in comment
    if(HasPositionWithComment("scalp"))
        Print("Found scalp position");
    else
        Print("No scalp positions found");
}
```

### Get External ID (Exchange Trading)

```mql5
void GetExchangePositionInfo()
{
    if(PositionSelect(_Symbol))
    {
        string externalId = PositionGetString(POSITION_EXTERNAL_ID);

        if(externalId != "")
        {
            PrintFormat("Exchange Position ID: %s", externalId);
        }
        else
        {
            Print("This is not an exchange position or no external ID set");
        }
    }
}
```

### Display Complete Position Info with String Properties

```mql5
void DisplayFullPositionInfo(string symbolName)
{
    if(!PositionSelect(symbolName))
    {
        PrintFormat("Failed to select position for %s", symbolName);
        return;
    }

    //--- String properties
    string symbol      = PositionGetString(POSITION_SYMBOL);
    string comment     = PositionGetString(POSITION_COMMENT);
    string externalId  = PositionGetString(POSITION_EXTERNAL_ID);

    //--- Integer properties
    ulong ticket       = PositionGetInteger(POSITION_TICKET);
    long type          = PositionGetInteger(POSITION_TYPE);
    long magic         = PositionGetInteger(POSITION_MAGIC);

    //--- Double properties
    double volume      = PositionGetDouble(POSITION_VOLUME);
    double openPrice   = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    double profit      = PositionGetDouble(POSITION_PROFIT);

    //--- Display all
    PrintFormat("=== Position: %s ===", symbol);
    PrintFormat("Ticket:        %I64u", ticket);
    PrintFormat("Type:          %s", (type == POSITION_TYPE_BUY ? "BUY" : "SELL"));
    PrintFormat("Magic:         %d", magic);
    PrintFormat("Volume:        %.2f", volume);
    PrintFormat("Open Price:    %.5f", openPrice);
    PrintFormat("Current Price: %.5f", currentPrice);
    PrintFormat("Profit:        %.2f", profit);
    PrintFormat("Comment:       %s", comment);
    PrintFormat("External ID:   %s", externalId);
}
```

### Using Variant 2 (Return Status)

```mql5
void SafeGetStringProperties()
{
    if(PositionSelect(_Symbol))
    {
        string symbol, comment;
        bool success;

        success = PositionGetString(POSITION_SYMBOL, symbol);
        if(success)
        {
            PrintFormat("Symbol: %s", symbol);
        }
        else
        {
            Print("Failed to get symbol");
        }

        success = PositionGetString(POSITION_COMMENT, comment);
        if(success)
        {
            PrintFormat("Comment: %s", comment);
        }
        else
        {
            Print("Failed to get comment");
        }
    }
}
```

### Parse Comment for Data

```mql5
//--- Comment format: "Entry:123.45|TP:124.00|SL:123.00"
void ParsePositionComment()
{
    if(PositionSelect(_Symbol))
    {
        string comment = PositionGetString(POSITION_COMMENT);

        if(comment == "")
        {
            Print("Position has no comment");
            return;
        }

        //--- Parse key-value pairs
        string pairs[];
        StringSplit(comment, '|', pairs);

        for(int i = 0; i < ArraySize(pairs); i++)
        {
            string keyValue[];
            StringSplit(pairs[i], ':', keyValue);

            if(ArraySize(keyValue) == 2)
            {
                PrintFormat("%s = %s", keyValue[0], keyValue[1]);
            }
        }
    }
}
```

## Error Handling

```mql5
void SafeGetStringProperty()
{
    if(PositionSelect(_Symbol))
    {
        ResetLastError();
        string comment = PositionGetString(POSITION_COMMENT);

        //--- Check for error
        int error = GetLastError();
        if(error != 0)
        {
            PrintFormat("PositionGetString failed with error %d", error);
            return;
        }

        //--- Note: empty comment is valid (not an error)
        PrintFormat("Position comment: %s", comment);
    }
}
```

## Best Practices

1. **Always select a position first**
   ```mql5
   //--- Wrong
   string symbol = PositionGetString(POSITION_SYMBOL);  // Not selected!

   //--- Correct
   if(PositionSelect(symbol))
       string symbol = PositionGetString(POSITION_SYMBOL);
   ```

2. **Handle empty strings properly**
   - Empty comment is valid (not necessarily an error)
   - Empty external ID may mean it's not an exchange position
   - Use GetLastError() to distinguish errors from valid empty values

3. **Use Variant 2 for better error handling**
   ```mql5
   string value;
   if(PositionGetString(POSITION_COMMENT, value))
   {
       //--- Use value
   }
   ```

4. **Leverage comments for position tracking**
   ```mql5
   //--- When opening position
   request.comment = StringFormat("EA:%s|Strategy:%d", EA_NAME, STRATEGY_ID);

   //--- When filtering
   if(StringFind(comment, "EA:MyEA") >= 0)
   {
       //--- This is my EA's position
   }
   ```

5. **Combine with other property getters**
   ```mql5
   ulong   ticket   = PositionGetInteger(POSITION_TICKET);
   string  symbol   = PositionGetString(POSITION_SYMBOL);
   string  comment  = PositionGetString(POSITION_COMMENT);
   double  profit   = PositionGetDouble(POSITION_PROFIT);
   ```

## Related Functions

- [PositionGetDouble()](positiongetdouble.md) - Get double properties
- [PositionGetInteger()](positiongetinteger.md) - Get integer properties
- [PositionSelect()](positionselect.md) - Select position by symbol
- [PositionGetSymbol()](positiongetsymbol.md) - Get symbol and auto-select
- [PositionGetTicket()](positiongetticket.md) - Get ticket and auto-select

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [ENUM_POSITION_PROPERTY_STRING](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
