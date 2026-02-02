# PositionGetInteger

Returns the requested property of an open position. The position property must be of `datetime` or `int` type. The position must be pre-selected using `PositionGetSymbol()` or `PositionSelect()`.

## Function Signature

Two variants are available:

### Variant 1: Immediately Returns Value

```mql5
long PositionGetInteger(
    ENUM_POSITION_PROPERTY_INTEGER  property_id     // Position property identifier
);
```

### Variant 2: Returns Success Status

```mql5
bool PositionGetInteger(
    ENUM_POSITION_PROPERTY_INTEGER  property_id,    // Position property identifier
    long&                           long_var        // Variable to receive the value
);
```

## Parameters

| Parameter | Type | Direction | Description |
|-----------|------|-----------|-------------|
| `property_id` | `ENUM_POSITION_PROPERTY_INTEGER` | [in] | Identifier of the position property |
| `long_var` | `long&` | [out] | Variable of `long` type to accept the property value |

## Return Value

**Variant 1**: Returns the property value as `long`. Returns 0 if the function fails.

**Variant 2**: Returns `true` if successful, `false` otherwise. If successful, the value is placed in the `long_var` variable.

## Position Properties (Integer)

| Property | Type | Description |
|----------|------|-------------|
| `POSITION_TICKET` | long | Position ticket. Unique number assigned to each newly opened position. Usually matches the order ticket except when changed by service operations (e.g., swap charges with re-opening). |
| `POSITION_TIME` | datetime | Position open time |
| `POSITION_TIME_MSC` | long | Position opening time in milliseconds since 01.01.1970 |
| `POSITION_TIME_UPDATE` | datetime | Position last change time |
| `POSITION_TIME_UPDATE_MSC` | long | Position last change time in milliseconds since 01.01.1970 |
| `POSITION_TYPE` | `ENUM_POSITION_TYPE` | Position type (BUY or SELL) |
| `POSITION_MAGIC` | long | Position magic number (see `ORDER_MAGIC`) |
| `POSITION_IDENTIFIER` | long | Position identifier - a unique number that doesn't change throughout the position's life cycle. Matches the order ticket used to open the position. |
| `POSITION_REASON` | `ENUM_POSITION_REASON` | The reason for opening the position |

## Position Type Enumeration

```mql5
enum ENUM_POSITION_TYPE
{
    POSITION_TYPE_BUY,   // Buy
    POSITION_TYPE_SELL   // Sell
};
```

## Position Reason Enumeration

```mql5
enum ENUM_POSITION_REASON
{
    POSITION_REASON_CLIENT,   // Opened from desktop terminal
    POSITION_REASON_MOBILE,   // Opened from mobile app
    POSITION_REASON_WEB,      // Opened from web platform
    POSITION_REASON_EXPERT    // Opened by MQL5 program (EA or script)
};
```

## Code Examples

### Basic Usage - Position Time Properties

```mql5
//+------------------------------------------------------------------+
//| Trade function                                                   |
//+------------------------------------------------------------------+
void OnTrade()
{
    //--- Check if position exists and display change time
    if(PositionSelect(_Symbol))
    {
        //--- Get position ID for further work
        ulong position_ID = PositionGetInteger(POSITION_IDENTIFIER);
        Print(_Symbol, " position #", position_ID);

        //--- Get position creation time in milliseconds since 01.01.1970
        long create_time_msc = PositionGetInteger(POSITION_TIME_MSC);
        PrintFormat("Position #%d  POSITION_TIME_MSC = %I64d milliseconds => %s",
                   position_ID,
                   create_time_msc,
                   TimeToString(create_time_msc / 1000));

        //--- Get position last change time in seconds since 01.01.1970
        long update_time_sec = PositionGetInteger(POSITION_TIME_UPDATE);
        PrintFormat("Position #%d  POSITION_TIME_UPDATE = %I64d seconds => %s",
                   position_ID,
                   update_time_sec,
                   TimeToString(update_time_sec));

        //--- Get position last change time in milliseconds since 01.01.1970
        long update_time_msc = PositionGetInteger(POSITION_TIME_UPDATE_MSC);
        PrintFormat("Position #%d  POSITION_TIME_UPDATE_MSC = %I64d milliseconds => %s",
                   position_ID,
                   update_time_msc,
                   TimeToString(update_time_msc / 1000));
    }
}
```

### Get Position Type

```mql5
string GetPositionTypeString(string symbolName)
{
    if(!PositionSelect(symbolName))
        return "No position";

    long type = PositionGetInteger(POSITION_TYPE);

    switch(type)
    {
        case POSITION_TYPE_BUY:
            return "BUY";
        case POSITION_TYPE_SELL:
            return "SELL";
        default:
            return "UNKNOWN";
    }
}

void CheckCurrentSymbolPosition()
{
    string type = GetPositionTypeString(_Symbol);
    PrintFormat("Position on %s: %s", _Symbol, type);
}
```

### Get Position Ticket and Magic Number

```mql5
void GetPositionIdentifier(string symbolName)
{
    if(!PositionSelect(symbolName))
    {
        PrintFormat("No position found for %s", symbolName);
        return;
    }

    //--- Get ticket
    ulong ticket = PositionGetInteger(POSITION_TICKET);

    //--- Get magic number
    long magic = PositionGetInteger(POSITION_MAGIC);

    //--- Get identifier (doesn't change through life cycle)
    long identifier = PositionGetInteger(POSITION_IDENTIFIER);

    PrintFormat("Position %s:", symbolName);
    PrintFormat("  Ticket:     %I64u", ticket);
    PrintFormat("  Magic:      %d", magic);
    PrintFormat("  Identifier: %I64u", identifier);
}
```

### Check Position by Magic Number

```mql5
bool HasPositionWithMagic(long magicNumber)
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        long magic = PositionGetInteger(POSITION_MAGIC);

        if(magic == magicNumber)
            return true;
    }

    return false;
}

void CheckMyExpertPositions()
{
    #define EXPERT_MAGIC 123456

    if(HasPositionWithMagic(EXPERT_MAGIC))
        Print("Expert has open positions");
    else
        Print("Expert has no open positions");
}
```

### Identify Position Source

```mql5
string GetPositionSourceString()
{
    if(!PositionSelect(_Symbol))
        return "No position";

    long reason = PositionGetInteger(POSITION_REASON);

    switch(reason)
    {
        case POSITION_REASON_CLIENT:
            return "Desktop Terminal";
        case POSITION_REASON_MOBILE:
            return "Mobile App";
        case POSITION_REASON_WEB:
            return "Web Platform";
        case POSITION_REASON_EXPERT:
            return "Expert Advisor/Script";
        default:
            return "Unknown";
    }
}

void AnalyzePositions()
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        string symbol = PositionGetString(POSITION_SYMBOL);
        string source = GetPositionSourceString();

        PrintFormat("#%I64u %s - Source: %s", ticket, symbol, source);
    }
}
```

### Format Time with Milliseconds

```mql5
string TimeMscToString(const long time_msc, int flags = TIME_DATE | TIME_MINUTES | TIME_SECONDS)
{
    return(TimeToString(time_msc / 1000, flags) + "." + IntegerToString(time_msc % 1000, 3, '0'));
}

void DisplayPositionTimeInfo()
{
    if(PositionSelect(_Symbol))
    {
        long timeMsc = PositionGetInteger(POSITION_TIME_MSC);
        long updateTimeMsc = PositionGetInteger(POSITION_TIME_UPDATE_MSC);

        PrintFormat("Open Time:   %s", TimeMscToString(timeMsc));
        PrintFormat("Update Time: %s", TimeMscToString(updateTimeMsc));

        //--- Calculate position age
        long ageSeconds = (TimeCurrent() - (timeMsc / 1000));
        PrintFormat("Position Age: %s", TimeToString(ageSeconds, TIME_SECONDS));
    }
}
```

### Complete Position Info (Integer Properties)

```mql5
void PrintPositionIntegerProperties(string symbolName)
{
    if(!PositionSelect(symbolName))
    {
        PrintFormat("Failed to select position for %s", symbolName);
        return;
    }

    PrintFormat("=== Position Integer Properties: %s ===", symbolName);

    //--- Ticket
    ulong ticket = PositionGetInteger(POSITION_TICKET);
    PrintFormat("Ticket:           %I64u", ticket);

    //--- Identifier
    long identifier = PositionGetInteger(POSITION_IDENTIFIER);
    PrintFormat("Identifier:       %I64u", identifier);

    //--- Magic
    long magic = PositionGetInteger(POSITION_MAGIC);
    PrintFormat("Magic Number:     %d", magic);

    //--- Type
    long type = PositionGetInteger(POSITION_TYPE);
    PrintFormat("Type:             %s",
               (type == POSITION_TYPE_BUY ? "BUY" : "SELL"));

    //--- Reason
    long reason = PositionGetInteger(POSITION_REASON);
    string reasonStr = "";
    switch(reason)
    {
        case POSITION_REASON_CLIENT:  reasonStr = "Client"; break;
        case POSITION_REASON_MOBILE:  reasonStr = "Mobile"; break;
        case POSITION_REASON_WEB:     reasonStr = "Web"; break;
        case POSITION_REASON_EXPERT:  reasonStr = "Expert"; break;
    }
    PrintFormat("Reason:           %s", reasonStr);

    //--- Times
    long time = PositionGetInteger(POSITION_TIME);
    PrintFormat("Open Time:        %s", TimeToString(time));

    long timeMsc = PositionGetInteger(POSITION_TIME_MSC);
    PrintFormat("Open Time (ms):   %s", TimeMscToString(timeMsc));

    long updateTime = PositionGetInteger(POSITION_TIME_UPDATE);
    PrintFormat("Update Time:      %s", TimeToString(updateTime));

    long updateTimeMsc = PositionGetInteger(POSITION_TIME_UPDATE_MSC);
    PrintFormat("Update Time (ms): %s", TimeMscToString(updateTimeMsc));
}
```

## Error Handling

```mql5
void SafeGetIntegerProperty()
{
    if(PositionSelect(_Symbol))
    {
        ResetLastError();
        long ticket = PositionGetInteger(POSITION_TICKET);

        //--- Check for error
        int error = GetLastError();
        if(error != 0 || ticket == 0)
        {
            PrintFormat("PositionGetInteger failed with error %d", error);
            return;
        }

        PrintFormat("Position ticket: %I64u", ticket);
    }
}
```

## Best Practices

1. **Always select a position first**
   ```mql5
   if(PositionSelect(symbol))
       long ticket = PositionGetInteger(POSITION_TICKET);
   ```

2. **Use POSITION_IDENTIFIER for tracking**
   - Doesn't change through position life cycle
   - Use for linking orders and deals to position
   - `POSITION_TICKET` may change due to service operations

3. **Handle time values properly**
   ```mql5
   long timeMsc = PositionGetInteger(POSITION_TIME_MSC);
   datetime time = (datetime)(timeMsc / 1000);  // Convert to seconds
   ```

4. **Check magic numbers for EA positions**
   ```mql5
   long magic = PositionGetInteger(POSITION_MAGIC);
   if(magic == MY_EA_MAGIC)
   {
       //--- This is my EA's position
   }
   ```

5. **Use POSITION_TIME_UPDATE for monitoring changes**
   ```mql5
   long lastUpdate = PositionGetInteger(POSITION_TIME_UPDATE);
   if(lastUpdate > lastCheckedTime)
   {
       //--- Position was modified
   }
   ```

## Related Functions

- [PositionGetDouble()](positiongetdouble.md) - Get double properties
- [PositionGetString()](positiongetstring.md) - Get string properties
- [PositionSelect()](positionselect.md) - Select position by symbol
- [PositionGetSymbol()](positiongetsymbol.md) - Get symbol and auto-select
- [PositionGetTicket()](positiongetticket.md) - Get ticket and auto-select

## See Also

- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [ENUM_POSITION_PROPERTY_INTEGER](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [ENUM_POSITION_TYPE](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
- [ENUM_POSITION_REASON](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties)
