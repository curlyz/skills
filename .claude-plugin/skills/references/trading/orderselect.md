# OrderSelect

Selects an order to work with. Returns true if the function has been successfully completed. Returns false if the function completion has failed.

## Function Signature

```mql5
bool  OrderSelect(
   ulong  ticket  // Order ticket
   );
```

## Parameters

### ticket
- **Type**: `ulong`
- **Description**: Order ticket

## Return Value

- **Type**: `bool`
- **Returns**: `true` if successful, `false` otherwise
- **Error handling**: Call `GetLastError()` to get error code if function fails

## Notes

- Selects an order for further operations using OrderGetDouble(), OrderGetInteger(), OrderGetString()
- The order must exist in the list of current pending orders
- Unlike OrderGetTicket(), which selects by index, OrderSelect() selects by ticket number
- After selection, you can access order properties using the appropriate getter functions

## Example

```mql5
#define EXPERT_MAGIC  123456
#define OFFSET        50             // offset from the current price to place the order, in points
#define DIRECTION     ORDER_TYPE_BUY_LIMIT  // order type
#define VOLUME        1.0            // volume
#define DEVIATION     2              // allowed deviation from the price

void OnStart()
{
   MqlTradeRequest request = {};
   MqlTradeResult  result  = {};
   double          order_price = 0;

   // Pending order placing parameters
   request.action    = TRADE_ACTION_PENDING;
   request.symbol    = _Symbol;
   request.volume    = VOLUME;
   request.deviation = DEVIATION;
   request.magic     = EXPERT_MAGIC;

   // Check operation type
   switch(DIRECTION)
   {
      case ORDER_TYPE_BUY_LIMIT:
         request.type  = ORDER_TYPE_BUY_LIMIT;
         order_price   = SymbolInfoDouble(_Symbol, SYMBOL_ASK) - OFFSET * _Point;
         request.price = NormalizeDouble(order_price, _Digits);
         break;

      case ORDER_TYPE_SELL_LIMIT:
         request.type  = ORDER_TYPE_SELL_LIMIT;
         order_price   = SymbolInfoDouble(_Symbol, SYMBOL_BID) + OFFSET * _Point;
         request.price = NormalizeDouble(order_price, _Digits);
         break;

      case ORDER_TYPE_BUY_STOP:
         request.type  = ORDER_TYPE_BUY_STOP;
         order_price   = SymbolInfoDouble(_Symbol, SYMBOL_ASK) + OFFSET * _Point;
         request.price = NormalizeDouble(order_price, _Digits);
         break;

      case ORDER_TYPE_SELL_STOP:
         request.type  = ORDER_TYPE_SELL_STOP;
         order_price   = SymbolInfoDouble(_Symbol, SYMBOL_BID) - OFFSET * _Point;
         request.price = NormalizeDouble(order_price, _Digits);
         break;

      default:
         Alert("This example is only for placing pending orders BuyLimit, SellLimit, BuyStop and SellStop");
         break;
   }

   // Send a request
   if(!OrderSend(request, result))
   {
      Print("OrderSend error ", GetLastError());
      return;
   }

   // Display operation data
   PrintFormat("Trade request result: retcode=%u, order=%I64u", result.retcode, result.order);

   // Get the order ticket from the trade operation result and select the order by ticket
   ulong ticket = result.order;
   ResetLastError();
   if(!OrderSelect(ticket))
   {
      PrintFormat("OrderSelect(%I64u) failed. Error %d", ticket, GetLastError());
      return;
   }

   // Display the data of the selected order in the journal
   ENUM_ORDER_TYPE type   = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);
   long            time   = OrderGetInteger(ORDER_TIME_SETUP_MSC);
   double          price  = OrderGetDouble(ORDER_PRICE_OPEN);
   double          volume = OrderGetDouble(ORDER_VOLUME_CURRENT);
   string          symbol = OrderGetString(ORDER_SYMBOL);
   int             digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

   PrintFormat("Current selected order: %s %.2f %s #%I64u at %.*f, %s",
               symbol, volume, OrderTypeDescription(type), ticket, digits, price,
               TimeMscToString(time));
}

string TimeMscToString(const long time_msc, int flags = TIME_DATE|TIME_MINUTES|TIME_SECONDS)
{
   return(TimeToString(time_msc / 1000, flags) + "." + IntegerToString(time_msc % 1000, 3, '0'));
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
      default:                        return("Unknown order type");
   }
}
```

## See Also

- [OrderGetTicket()](./ordergetticket.md) - Select an order by index
- [OrderGetInteger()](./ordergetinteger.md) - Get integer properties of an order
- [OrderGetDouble()](./ordergetdouble.md) - Get double properties of an order
- [OrderGetString()](./ordergetstring.md) - Get string properties of an order
