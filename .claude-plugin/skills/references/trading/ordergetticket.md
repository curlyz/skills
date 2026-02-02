# OrderGetTicket

Returns ticket of a corresponding order and automatically selects the order for further working with it using functions.

## Function Signature

```mql5
ulong  OrderGetTicket(
   int  index  // Number in the list of orders
   );
```

## Parameters

### index
- **Type**: `int`
- **Description**: Number of an order in the list of current orders (0 to OrdersTotal()-1)

## Return Value

- **Type**: `ulong`
- **Returns**: Order ticket if successful, 0 otherwise
- **Error handling**: Call `GetLastError()` to get error code if function fails

## Notes

- Do not confuse current pending orders with positions
  - An order is a request to conduct a transaction
  - A position is a result of one or more deals
- For the "netting" interpretation of positions (ACCOUNT_MARGIN_MODE_RETAIL_NETTING and ACCOUNT_MARGIN_MODE_EXCHANGE), only one position can exist for a symbol at any moment of time
- If individual positions are allowed (ACCOUNT_MARGIN_MODE_RETAIL_HEDGING), multiple positions can be open for one symbol
- Function OrderGetTicket() copies data about an order into the program environment
- Further calls of OrderGetDouble(), OrderGetInteger(), OrderGetString() return the earlier copied data
- The order itself may no longer exist (or its properties may have changed), but data of this order still can be obtained
- To ensure receipt of fresh data about an order, it is recommended to call OrderGetTicket() right before referring to them

## Example

```mql5
void OnStart()
{
   ulong    ticket;
   double   open_price;
   double   initial_volume;
   datetime time_setup;
   string   symbol;
   string   type;
   long     order_magic;
   long     positionID;

   // Number of current pending orders
   uint total = OrdersTotal();

   // Go through orders in a loop
   for(uint i = 0; i < total; i++)
   {
      // Return order ticket by its position in the list
      if((ticket = OrderGetTicket(i)) > 0)
      {
         // Return order properties
         open_price     = OrderGetDouble(ORDER_PRICE_OPEN);
         time_setup     = (datetime)OrderGetInteger(ORDER_TIME_SETUP);
         symbol         = OrderGetString(ORDER_SYMBOL);
         order_magic    = OrderGetInteger(ORDER_MAGIC);
         positionID     = OrderGetInteger(ORDER_POSITION_ID);
         initial_volume = OrderGetDouble(ORDER_VOLUME_INITIAL);
         type           = EnumToString(ENUM_ORDER_TYPE(OrderGetInteger(ORDER_TYPE)));

         // Prepare and show information about the order
         printf("#ticket %d %s %G %s at %G was set up at %s",
                ticket,           // order ticket
                type,             // type
                initial_volume,   // placed volume
                symbol,           // symbol
                open_price,       // specified open price
                TimeToString(time_setup));  // time of order placing
      }
   }
}
```

## See Also

- [OrdersTotal()](./orderstotal.md) - Returns the number of current orders
- [OrderSelect()](./orderselect.md) - Selects an order for further operations
- [OrderGetInteger()](./ordergetinteger.md) - Get integer properties of an order
- [OrderGetDouble()](./ordergetdouble.md) - Get double properties of an order
- [OrderGetString()](./ordergetstring.md) - Get string properties of an order
