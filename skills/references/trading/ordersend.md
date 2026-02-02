# OrderSend

The OrderSend() function is used for executing trade operations by sending requests to a trade server.

## Function Signature

```mql5
bool  OrderSend(
   const MqlTradeRequest&  request,  // Trade request structure
   MqlTradeResult&         result    // Trade result structure
   );
```

## Parameters

### request
- **Type**: `const MqlTradeRequest&`
- **Description**: Pointer to a structure of MqlTradeRequest type describing the trade activity of the client

### result
- **Type**: `MqlTradeResult&`
- **Description**: Pointer to a structure of MqlTradeResult type describing the result of trade operation in case of a successful completion

## MqlTradeRequest Structure

```mql5
struct MqlTradeRequest
{
   ENUM_TRADE_REQUEST_ACTIONS action;      // Trade action type
   ulong                       magic;      // Expert Advisor ID (Magic Number)
   ulong                       order;      // Order ticket
   string                      symbol;     // Symbol name
   double                      volume;     // Volume of a position or order
   double                      price;      // Price
   double                      stoplimit;  // StopLimit level
   double                      sl;         // Stop Loss level
   double                      tp;         // Take Profit level
   ulong                       deviation;  // Maximal acceptable deviation from the requested price
   ENUM_ORDER_TYPE             type;       // Order type
   ENUM_ORDER_TYPE_FILLING     type_filling;   // Order execution type
   ENUM_ORDER_TYPE_TIME        type_time;      // Order lifetime type
   datetime                    expiration;     // Order expiration time
   string                      comment;        // Order comment
   ulong                       position;       // Position ticket
   ulong                       position_by;    // Ticket of an opposite position
};
```

## MqlTradeResult Structure

```mql5
struct MqlTradeResult
{
   uint   retcode;      // Return code
   ulong  deal;         // Deal ticket, if it is performed
   ulong  order;        // Order ticket, if it is performed
   double  volume;      // Volume, specified in the order
   double  price;       // Price, specified in the order
   double  bid;         // Current Bid price
   double  ask;         // Current Ask price
   string  comment;     // Comment to the operation (error description)
   uint   request_id;   // Request ID
   uint   retcode_ext;  // Extended return code
};
```

## Return Value

- **Type**: `bool`
- **Returns**: `true` if the request has been sent to the server successfully, `false` otherwise

## Notes

- The function sends a trade request to the server synchronously - it waits for a response from the server
- To send an asynchronous request without waiting for a result, use OrderSendAsync()
- Before sending a request, it is recommended to use OrderCheck() to verify if there are enough funds
- Common return codes in result.retcode:
  - 10004: Request already processed
  - 10006: Order accepted
  - 10007: Order accepted for execution
  - 10008: Order placed
  - 10009: Request executed
  - 10010: Request executed partially
  - 10011: Request processing error
  - 10012: Request timeout
  - 10013: Invalid request
  - 10014: Invalid volume
  - 10015: Invalid price
  - 10016: Invalid stops
  - 10017: Trade disabled
  - 10018: Market closed
  - 10019: Insufficient funds
  - 10020: Prices changed
  - 10021: No quotes
  - 10022: Invalid order expiration
  - 10023: Order state changed
  - 10024: Too many requests
  - 10025: No changes
  - 10026: AutoTrading disabled by client terminal
  - 10027: AutoTrading disabled by client terminal settings
  - 10028: Request blocked by client terminal (requests blocked in explosive mode)
  - 10029: Connection lost or was not established
  - 10030: Request not allowed (only for trading operations)
  - 10031: Trade operations are stopped (exchange trading session ended)
  - 10032: Market closed (exchange trading session ended)
  - 10033: Invalid order (opposite side order not found)
  - 10034: Position with the specified POSITION_ID not found
  - 10035: Close by opposite position is allowed only with POSITION_BY_ID
  - 10036: Close by opposite position is allowed only for hedging accounts
  - 10038: Multi-close error: Multi-close was attempted, but only one position was found
  - 10039: Close by is allowed only for hedging accounts
  - 10040: Too many requests (frequency limit)

## Example

```mql5
input long order_magic = 55555;

void OnStart()
{
   // Make sure that the account is demo
   if(AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_REAL)
   {
      Alert("Script operation is not allowed on a live account!");
      return;
   }

   // Place or delete order
   if(GetOrdersTotalByMagic(order_magic) == 0)
   {
      // No current orders - place an order
      uint res = SendRandomPendingOrder(order_magic);
      Print("Return code of the trade server ", res);
   }
   else  // There are orders - delete orders
   {
      DeleteAllOrdersByMagic(order_magic);
   }
}

int GetOrdersTotalByMagic(long const magic_number)
{
   ulong order_ticket;
   int   total = 0;

   // Go through all pending orders
   for(int i = 0; i < OrdersTotal(); i++)
      if((order_ticket = OrderGetTicket(i)) > 0)
         if(magic_number == OrderGetInteger(ORDER_MAGIC))
            total++;

   return(total);
}

void DeleteAllOrdersByMagic(long const magic_number)
{
   ulong order_ticket;

   // Go through all pending orders
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if((order_ticket = OrderGetTicket(i)) > 0)
      {
         // Order with appropriate ORDER_MAGIC
         if(magic_number == OrderGetInteger(ORDER_MAGIC))
         {
            MqlTradeResult result  = {};
            MqlTradeRequest request = {};

            request.order  = order_ticket;
            request.action = TRADE_ACTION_REMOVE;
            OrderSend(request, result);

            // Write the server reply to log
            Print(__FUNCTION__, ": ", result.comment, " reply code ", result.retcode);
         }
      }
   }
}

uint SendRandomPendingOrder(long const magic_number)
{
   // Prepare a request
   MqlTradeRequest request = {};

   request.action = TRADE_ACTION_PENDING;  // Setting a pending order
   request.magic  = magic_number;           // ORDER_MAGIC
   request.symbol = _Symbol;                // Symbol
   request.volume = 0.1;                    // Volume in 0.1 lots
   request.sl     = 0;                      // Stop Loss is not specified
   request.tp     = 0;                      // Take Profit is not specified

   // Form the order type
   request.type = GetRandomType();          // Order type

   // Form the price for the pending order
   request.price = GetRandomPrice(request.type);  // Open price

   // Send a trade request
   MqlTradeResult result = {};
   OrderSend(request, result);

   // Write the server reply to log
   Print(__FUNCTION__, ":", result.comment);
   if(result.retcode == 10016)
      Print(result.bid, result.ask, result.price);

   // Return code of the trade server reply
   return result.retcode;
}

ENUM_ORDER_TYPE GetRandomType()
{
   int t = MathRand() % 4;  // 0<=t<4

   switch(t)
   {
      case(0): return(ORDER_TYPE_BUY_LIMIT);
      case(1): return(ORDER_TYPE_SELL_LIMIT);
      case(2): return(ORDER_TYPE_BUY_STOP);
      case(3): return(ORDER_TYPE_SELL_STOP);
   }

   return(WRONG_VALUE);
}

double GetRandomPrice(ENUM_ORDER_TYPE type)
{
   int t = (int)type;

   // Stop levels for the symbol
   int distance = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);

   // Receive data of the last tick
   MqlTick last_tick = {};
   SymbolInfoTick(_Symbol, last_tick);

   // Calculate price according to the type
   double price;

   if(t == 2 || t == 5)  // ORDER_TYPE_BUY_LIMIT or ORDER_TYPE_SELL_STOP
   {
      price = last_tick.bid;  // Depart from price Bid
      price = price - (distance + (MathRand() % 10) * 5) * _Point;
   }
   else  // ORDER_TYPE_SELL_LIMIT or ORDER_TYPE_BUY_STOP
   {
      price = last_tick.ask;  // Depart from price Ask
      price = price + (distance + (MathRand() % 10) * 5) * _Point;
   }

   return(price);
}
```

## See Also

- [OrderSendAsync()](./ordersendasync.md) - Send trade request asynchronously
- [OrderCheck()](./ordercheck.md) - Verify if there are enough funds for a trade operation
- [OrderCalcMargin()](./ordercalcmargin.md) - Calculate margin for a trade operation
