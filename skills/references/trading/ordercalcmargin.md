# OrderCalcMargin

Calculates the margin required for the specified order type, on the current account, in the current market environment, not taking into account current pending orders and open positions.

## Function Signature

```mql5
bool  OrderCalcMargin(
   ENUM_ORDER_TYPE  action,      // Order type
   string           symbol,      // Symbol name
   double           volume,      // Volume of the trade operation
   double           price,       // Open price
   double&          margin       // Variable to receive the calculated margin
   );
```

## Parameters

### action
- **Type**: `ENUM_ORDER_TYPE`
- **Description**: The order type. Can be one of the values of the `ENUM_ORDER_TYPE` enumeration.
- **Valid values**: `ORDER_TYPE_BUY`, `ORDER_TYPE_SELL`, `ORDER_TYPE_BUY_LIMIT`, `ORDER_TYPE_SELL_LIMIT`, `ORDER_TYPE_BUY_STOP`, `ORDER_TYPE_SELL_STOP`, `ORDER_TYPE_BUY_STOP_LIMIT`, `ORDER_TYPE_SELL_STOP_LIMIT`

### symbol
- **Type**: `string`
- **Description**: Symbol name (e.g., "EURUSD", "GBPUSD")

### volume
- **Type**: `double`
- **Description**: Volume of the trade operation in lots

### price
- **Type**: `double`
- **Description**: Open price for the order

### margin
- **Type**: `double&` (output parameter)
- **Description**: Variable to receive the calculated margin value in the account currency

## Return Value

- **Type**: `bool`
- **Returns**: `true` if successful, `false` otherwise
- **Error handling**: Call `GetLastError()` to get error code if function fails

## Notes

- The calculation is performed as if there were no pending orders and open positions on the current account
- The margin value depends on many factors and can differ in different market environments
- The value is returned in the account currency
- Useful for pre-evaluating margin requirements before placing orders

## Example

```mql5
#define VOLUME     1.0   // Order volume
#define DEVIATION  100   // Distance for setting a pending order

void OnStart()
{
   string currency = AccountInfoString(ACCOUNT_CURRENCY);
   int array_types[8] = {
      ORDER_TYPE_BUY,
      ORDER_TYPE_SELL,
      ORDER_TYPE_BUY_LIMIT,
      ORDER_TYPE_SELL_LIMIT,
      ORDER_TYPE_BUY_STOP,
      ORDER_TYPE_SELL_STOP,
      ORDER_TYPE_BUY_STOP_LIMIT,
      ORDER_TYPE_SELL_STOP_LIMIT
   };

   // Loop through order types
   for(int i = 0; i < (int)array_types.Size(); i++)
   {
      // Get ORDER_TYPE_BUY or ORDER_TYPE_SELL type depending on the order type
      ENUM_ORDER_TYPE type = MarketOrderByOrderType((ENUM_ORDER_TYPE)array_types[i]);

      // Get the price depending on the order type
      double price = PriceByOrderType(_Symbol, type);

      // Calculate margin required for the specified order type
      double margin = EMPTY_VALUE;
      ResetLastError();
      if(!OrderCalcMargin(type, _Symbol, VOLUME, price, margin))
      {
         Print("OrderCalcMargin() failed. Error ", GetLastError());
         continue;
      }

      // Print the result
      PrintFormat("Margin required for %.2f %s order at price %.*f on %s symbol: %.2f %s",
                  VOLUME,
                  OrderTypeDescription((ENUM_ORDER_TYPE)i),
                  _Digits,
                  price,
                  _Symbol,
                  margin,
                  currency);
   }
}

// Helper function to return Buy or Sell order type
ENUM_ORDER_TYPE MarketOrderByOrderType(ENUM_ORDER_TYPE type)
{
   switch(type)
   {
      case ORDER_TYPE_BUY:
      case ORDER_TYPE_BUY_LIMIT:
      case ORDER_TYPE_BUY_STOP:
      case ORDER_TYPE_BUY_STOP_LIMIT:
         return(ORDER_TYPE_BUY);
      case ORDER_TYPE_SELL:
      case ORDER_TYPE_SELL_LIMIT:
      case ORDER_TYPE_SELL_STOP:
      case ORDER_TYPE_SELL_STOP_LIMIT:
         return(ORDER_TYPE_SELL);
   }
   return(WRONG_VALUE);
}

// Helper function to return open price by order type
double PriceByOrderType(const string symbol, const ENUM_ORDER_TYPE order_type)
{
   MqlTick tick = {};

   // Get the last prices by symbol
   if(!SymbolInfoTick(symbol, tick))
   {
      Print("SymbolInfoTick() failed. Error ", GetLastError());
      return 0;
   }

   // Return the price depending on the order type
   switch(order_type)
   {
      case ORDER_TYPE_BUY:
         return(tick.ask);
      case ORDER_TYPE_SELL:
         return(tick.bid);
      case ORDER_TYPE_BUY_LIMIT:
         return(NormalizeDouble(tick.ask - DEVIATION * _Point, _Digits));
      case ORDER_TYPE_SELL_LIMIT:
         return(NormalizeDouble(tick.bid + DEVIATION * _Point, _Digits));
      case ORDER_TYPE_BUY_STOP:
         return(NormalizeDouble(tick.ask + DEVIATION * _Point, _Digits));
      case ORDER_TYPE_SELL_STOP:
         return(NormalizeDouble(tick.bid - DEVIATION * _Point, _Digits));
      default:
         return(0);
   }
}

// Helper function to return order type description
string OrderTypeDescription(const ENUM_ORDER_TYPE order_type)
{
   switch(order_type)
   {
      case ORDER_TYPE_BUY:
         return("Buy");
      case ORDER_TYPE_SELL:
         return("Sell");
      case ORDER_TYPE_BUY_LIMIT:
         return("Buy Limit");
      case ORDER_TYPE_SELL_LIMIT:
         return("Sell Limit");
      case ORDER_TYPE_BUY_STOP:
         return("Buy Stop");
      case ORDER_TYPE_SELL_STOP:
         return("Sell Stop");
      case ORDER_TYPE_BUY_STOP_LIMIT:
         return("Buy Stop Limit");
      case ORDER_TYPE_SELL_STOP_LIMIT:
         return("Sell Stop Limit");
      default:
         return("Unknown order type");
   }
}
```

## Error Codes

Common errors:
- **Trade request failed**: Check if symbol exists and is valid
- **Invalid volume**: Volume must be within allowed range
- **Invalid price**: Price must be valid for the order type

## See Also

- [OrderCalcProfit()](./ordercalcprofit.md) - Calculate profit for a trade operation
- [OrderCheck()](./ordercheck.md) - Verify if there are enough funds for a trade operation
- [OrderSend()](./ordersend.md) - Send a trade request to the server
