# OrderGetString

Returns the requested order property, pre-selected using OrderGetTicket or OrderSelect. The order property must be of the string type.

## Function Signature

```mql5
// Variant 1: Immediately returns the property value
string  OrderGetString(
   ENUM_ORDER_PROPERTY_STRING  property_id  // Order property identifier
   );

// Variant 2: Returns success/failure and places value in output parameter
bool  OrderGetString(
   ENUM_ORDER_PROPERTY_STRING  property_id,  // Order property identifier
   string&                     string_var    // Variable to receive the property value
   );
```

## Parameters

### property_id
- **Type**: `ENUM_ORDER_PROPERTY_STRING`
- **Description**: Identifier of the order property
- **Valid values**:
  - `ORDER_COMMENT` - Order comment
  - `ORDER_SYMBOL` - Symbol name for the order
  - `ORDER_EXTERNAL_ID` - Order ID in an external system

### string_var (Variant 2 only)
- **Type**: `string&`
- **Description**: Variable of the string type that accepts the value of the requested property

## Return Value

- **Variant 1**: Returns the property value directly (empty string if failed)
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
      PrintFormat("String properties of an active pending order %s #%I64u:", type, ticket);

      // Display all string properties
      OrderPropertiesStringPrint(13);
   }
}

void OrderPropertiesStringPrint(const uint header_width = 0)
{
   OrderPropertyPrint("Comment:",     header_width, ORDER_COMMENT);
   OrderPropertyPrint("Symbol:",      header_width, ORDER_SYMBOL);
   OrderPropertyPrint("External ID:", header_width, ORDER_EXTERNAL_ID);
}

void OrderPropertyPrint(const string header, uint header_width,
                        ENUM_ORDER_PROPERTY_STRING property)
{
   string value = "";
   if(!OrderGetString(property, value))
      PrintFormat("Cannot get property %s, error=%d", EnumToString(property), GetLastError());
   else
   {
      uint w = (header_width == 0 ? header.Length() + 1 : header_width);
      PrintFormat("%-*s%-s", w, header, value);
   }
}

string OrderTypeDescription(const ENUM_ORDER_TYPE type)
{
   switch(type)
   {
      case ORDER_TYPE_BUY:            return("Buy");
      case ORDER_TYPE_SELL:           return("Sell");
      case ORDER_TYPE_BUY_LIMIT:      return("Buy Limit");
      case ORDER_TYPE_SELL_LIMIT:     return("Sell Limit");
      case ORDER_TYPE_BUY_STOP:       return("Buy Stop");
      case ORDER_TYPE_SELL_STOP:      return("Sell Stop");
      case ORDER_TYPE_BUY_STOP_LIMIT: return("Buy Stop Limit");
      case ORDER_TYPE_SELL_STOP_LIMIT:return("Sell Stop Limit");
      default:                        return("Unknown order type: " + (string)type);
   }
}
```

## See Also

- [OrderGetInteger()](./ordergetinteger.md) - Get integer properties of an order
- [OrderGetDouble()](./ordergetdouble.md) - Get double properties of an order
- [OrderGetTicket()](./ordergetticket.md) - Select an order by index in the list
