# OrderGetDouble

Returns the requested property of an order, pre-selected using OrderGetTicket or OrderSelect. The order property must be of the double type.

## Function Signature

```mql5
// Variant 1: Immediately returns the property value
double  OrderGetDouble(
   ENUM_ORDER_PROPERTY_DOUBLE  property_id  // Order property identifier
   );

// Variant 2: Returns success/failure and places value in output parameter
bool  OrderGetDouble(
   ENUM_ORDER_PROPERTY_DOUBLE  property_id,  // Order property identifier
   double&                     double_var    // Variable to receive the property value
   );
```

## Parameters

### property_id
- **Type**: `ENUM_ORDER_PROPERTY_DOUBLE`
- **Description**: Identifier of the order property
- **Valid values**:
  - `ORDER_VOLUME_INITIAL` - Initial volume
  - `ORDER_VOLUME_CURRENT` - Current (unfilled) volume
  - `ORDER_PRICE_OPEN` - Open price
  - `ORDER_SL` - Stop Loss level
  - `ORDER_TP` - Take Profit level
  - `ORDER_PRICE_CURRENT` - Current price for the order
  - `ORDER_PRICE_STOPLIMIT` - Limit order price when StopLimit order is activated

### double_var (Variant 2 only)
- **Type**: `double&`
- **Description**: Variable of the double type that accepts the value of the requested property

## Return Value

- **Variant 1**: Returns the property value directly (0 if failed)
- **Variant 2**: Returns `true` if successful, `false` otherwise
- **Error handling**: Call `GetLastError()` to get error code if function fails

## Notes

- An order must be pre-selected using OrderGetTicket() or OrderSelect() before calling this function
- The function returns cached data from the program environment
- To ensure receipt of fresh data about an order, call OrderGetTicket() right before referring to properties

## Example

```mql5
void OnStart()
{
   int total = OrdersTotal();
   for(int i = 0; i < total; i++)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0)
         continue;

      string type = OrderTypeDescription((ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE));
      PrintFormat("Double properties of an active pending order %s #%I64u:", type, ticket);

      // Display all double properties
      OrderPropertiesDoublePrint(16);
   }
}

void OrderPropertiesDoublePrint(const uint header_width = 0)
{
   string symbol = OrderGetString(ORDER_SYMBOL);
   int    digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

   OrderPropertyPrint("Volume initial:", header_width, 2, ORDER_VOLUME_INITIAL);
   OrderPropertyPrint("Volume current:", header_width, 2, ORDER_VOLUME_CURRENT);
   OrderPropertyPrint("Price open:",      header_width, digits, ORDER_PRICE_OPEN);
   OrderPropertyPrint("StopLoss:",        header_width, digits, ORDER_SL);
   OrderPropertyPrint("TakeProfit:",      header_width, digits, ORDER_TP);
   OrderPropertyPrint("Price current:",   header_width, digits, ORDER_PRICE_CURRENT);
   OrderPropertyPrint("StopLimit:",       header_width, digits, ORDER_PRICE_STOPLIMIT);
}

void OrderPropertyPrint(const string header, uint header_width, int digits,
                        ENUM_ORDER_PROPERTY_DOUBLE property)
{
   double value = 0;
   if(!OrderGetDouble(property, value))
      PrintFormat("Cannot get property %s, error=%d", EnumToString(property), GetLastError());
   else
   {
      uint w = (header_width == 0 ? header.Length() + 1 : header_width);
      PrintFormat("%-*s%-.*f", w, header, digits, value);
   }
}

string OrderTypeDescription(const ENUM_ORDER_TYPE type)
{
   switch(type)
   {
      case ORDER_TYPE_BUY:           return("Buy");
      case ORDER_TYPE_SELL:          return("Sell");
      case ORDER_TYPE_BUY_LIMIT:     return("Buy Limit");
      case ORDER_TYPE_SELL_LIMIT:    return("Sell Limit");
      case ORDER_TYPE_BUY_STOP:      return("Buy Stop");
      case ORDER_TYPE_SELL_STOP:     return("Sell Stop");
      case ORDER_TYPE_BUY_STOP_LIMIT:return("Buy Stop Limit");
      case ORDER_TYPE_SELL_STOP_LIMIT:return("Sell Stop Limit");
      default:                       return("Unknown order type");
   }
}
```

## See Also

- [OrderGetInteger()](./ordergetinteger.md) - Get integer properties of an order
- [OrderGetString()](./ordergetstring.md) - Get string properties of an order
- [OrderGetTicket()](./ordergetticket.md) - Select an order by index in the list
