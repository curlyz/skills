# OrderGetInteger

Returns the requested order property, pre-selected using OrderGetTicket or OrderSelect. Order property must be of the datetime, int type.

## Function Signature

```mql5
// Variant 1: Immediately returns the property value
long  OrderGetInteger(
   ENUM_ORDER_PROPERTY_INTEGER  property_id  // Order property identifier
   );

// Variant 2: Returns success/failure and places value in output parameter
bool  OrderGetInteger(
   ENUM_ORDER_PROPERTY_INTEGER  property_id,  // Order property identifier
   long&                        long_var      // Variable to receive the property value
   );
```

## Parameters

### property_id
- **Type**: `ENUM_ORDER_PROPERTY_INTEGER`
- **Description**: Identifier of the order property
- **Valid values**:
  - `ORDER_TICKET` - Order ticket
  - `ORDER_TIME_SETUP` - Order setup time
  - `ORDER_TYPE` - Order type
  - `ORDER_STATE` - Order state
  - `ORDER_TIME_EXPIRATION` - Order expiration time
  - `ORDER_TIME_DONE` - Order execution/expiration time
  - `ORDER_TIME_SETUP_MSC` - Order setup time in milliseconds
  - `ORDER_TIME_DONE_MSC` - Order execution/expiration time in milliseconds
  - `ORDER_TYPE_FILLING` - Order filling type
  - `ORDER_TYPE_TIME` - Order lifetime type
  - `ORDER_MAGIC` - Order Magic Number
  - `ORDER_REASON` - Order reason/source
  - `ORDER_POSITION_ID` - Position ID set on the order during execution
  - `ORDER_POSITION_BY_ID` - Opposite position ID for ORDER_TYPE_CLOSE_BY orders

### long_var (Variant 2 only)
- **Type**: `long&`
- **Description**: Variable of the long type that accepts the value of the requested property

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
      PrintFormat("Integer properties of an active pending order %s #%I64u:", type, ticket);

      // Display all integer properties
      OrderPropertiesIntegerPrint(17);
   }
}

void OrderPropertiesIntegerPrint(const uint header_width = 0)
{
   OrderPropertyPrint("Ticket:",           header_width, ORDER_TICKET);
   OrderPropertyPrint("Time setup:",       header_width, ORDER_TIME_SETUP);
   OrderPropertyPrint("Type:",             header_width, ORDER_TYPE);
   OrderPropertyPrint("State:",            header_width, ORDER_STATE);
   OrderPropertyPrint("Time expiration:",  header_width, ORDER_TIME_EXPIRATION);
   OrderPropertyPrint("Time done:",        header_width, ORDER_TIME_DONE);
   OrderPropertyPrint("Time setup msc:",   header_width, ORDER_TIME_SETUP_MSC);
   OrderPropertyPrint("Time done msc:",    header_width, ORDER_TIME_DONE_MSC);
   OrderPropertyPrint("Type filling:",     header_width, ORDER_TYPE_FILLING);
   OrderPropertyPrint("Type time:",        header_width, ORDER_TYPE_TIME);
   OrderPropertyPrint("Magic:",            header_width, ORDER_MAGIC);
   OrderPropertyPrint("Reason:",           header_width, ORDER_REASON);
   OrderPropertyPrint("Position ID:",      header_width, ORDER_POSITION_ID);
   OrderPropertyPrint("Position By ID:",   header_width, ORDER_POSITION_BY_ID);
}

void OrderPropertyPrint(const string header, uint header_width,
                        ENUM_ORDER_PROPERTY_INTEGER property)
{
   string svalue = "";
   long   lvalue = 0;

   if(!OrderGetInteger(property, lvalue))
      PrintFormat("Cannot get property %s, error=%d", EnumToString(property), GetLastError());
   else
   {
      switch(property)
      {
         case ORDER_TICKET:
         case ORDER_MAGIC:
         case ORDER_POSITION_ID:
         case ORDER_POSITION_BY_ID:
            svalue = (string)lvalue;
            break;

         case ORDER_TIME_SETUP:
         case ORDER_TIME_EXPIRATION:
         case ORDER_TIME_DONE:
            svalue = (lvalue != 0 ? TimeToString((datetime)lvalue, TIME_DATE|TIME_MINUTES|TIME_SECONDS) : "0");
            break;

         case ORDER_TIME_SETUP_MSC:
         case ORDER_TIME_DONE_MSC:
            svalue = (lvalue != 0 ? TimeMscToString(lvalue) : "0");
            break;

         case ORDER_TYPE:
            svalue = OrderTypeDescription((ENUM_ORDER_TYPE)lvalue);
            break;

         case ORDER_STATE:
            svalue = OrderStateDescription((ENUM_ORDER_STATE)lvalue);
            break;

         case ORDER_TYPE_FILLING:
            svalue = OrderTypeFillingDescription((ENUM_ORDER_TYPE_FILLING)lvalue);
            break;

         case ORDER_TYPE_TIME:
            svalue = OrderTypeTimeDescription((ENUM_ORDER_TYPE_TIME)lvalue);
            break;

         case ORDER_REASON:
            svalue = OrderReasonDescription((ENUM_ORDER_REASON)lvalue);
            break;

         default:
            svalue = "Unknown property";
            break;
      }

      uint w = (header_width == 0 ? header.Length() + 1 : header_width);
      PrintFormat("%-*s%-s", w, header, svalue);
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

string OrderStateDescription(ENUM_ORDER_STATE state)
{
   switch(state)
   {
      case ORDER_STATE_STARTED:         return("Started");
      case ORDER_STATE_PLACED:          return("Placed");
      case ORDER_STATE_CANCELED:        return("Canceled");
      case ORDER_STATE_PARTIAL:         return("Partial");
      case ORDER_STATE_FILLED:          return("Filled");
      case ORDER_STATE_REJECTED:        return("Rejected");
      case ORDER_STATE_EXPIRED:         return("Expired");
      case ORDER_STATE_REQUEST_ADD:     return("Request Add");
      case ORDER_STATE_REQUEST_MODIFY:  return("Request Modify");
      case ORDER_STATE_REQUEST_CANCEL:  return("Request Cancel");
      default:                          return("Unknown state: " + (string)state);
   }
}

string OrderTypeFillingDescription(const ENUM_ORDER_TYPE_FILLING type)
{
   switch(type)
   {
      case ORDER_FILLING_FOK:     return("Fill or Kill");
      case ORDER_FILLING_IOC:     return("Immediate or Cancel");
      case ORDER_FILLING_BOC:     return("Book or Cancel");
      case ORDER_FILLING_RETURN:  return("Return");
      default:                    return("Unknown type filling: " + (string)type);
   }
}

string OrderTypeTimeDescription(const ENUM_ORDER_TYPE_TIME type)
{
   switch(type)
   {
      case ORDER_TIME_GTC:           return("Time GTC");
      case ORDER_TIME_DAY:           return("Time Day");
      case ORDER_TIME_SPECIFIED:     return("Time Specified");
      case ORDER_TIME_SPECIFIED_DAY: return("Time Specified Day");
      default:                       return("Unknown type time: " + (string)type);
   }
}

string OrderReasonDescription(const ENUM_ORDER_REASON reason)
{
   switch(reason)
   {
      case ORDER_REASON_CLIENT: return("Client");
      case ORDER_REASON_MOBILE:  return("Mobile");
      case ORDER_REASON_WEB:     return("Web");
      case ORDER_REASON_EXPERT:  return("Expert");
      case ORDER_REASON_SL:      return("Stop Loss");
      case ORDER_REASON_TP:      return("Take Profit");
      case ORDER_REASON_SO:      return("Stop Out");
      default:                   return("Unknown reason: " + (string)reason);
   }
}

string TimeMscToString(const long time_msc, int flags = TIME_DATE|TIME_MINUTES|TIME_SECONDS)
{
   return(TimeToString(time_msc / 1000, flags) + "." + IntegerToString(time_msc % 1000, 3, '0'));
}
```

## See Also

- [OrderGetDouble()](./ordergetdouble.md) - Get double properties of an order
- [OrderGetString()](./ordergetstring.md) - Get string properties of an order
- [OrderGetTicket()](./ordergetticket.md) - Select an order by index in the list
