# OrderCalcProfit

Calculates the profit for the current account, in the current market conditions, based on the parameters passed. The function is used for pre-evaluation of the result of a trade operation.

## Function Signature

```mql5
bool  OrderCalcProfit(
   ENUM_ORDER_TYPE  action,       // Order type
   string           symbol,       // Symbol name
   double           volume,       // Volume of the trade operation
   double           price_open,   // Open price
   double           price_close,  // Close price
   double&          profit        // Variable to receive the calculated profit
   );
```

## Parameters

### action
- **Type**: `ENUM_ORDER_TYPE`
- **Description**: Type of the order, can be one of the two values: `ORDER_TYPE_BUY` or `ORDER_TYPE_SELL`
- **Valid values**: `ORDER_TYPE_BUY`, `ORDER_TYPE_SELL`

### symbol
- **Type**: `string`
- **Description**: Symbol name (e.g., "EURUSD", "GBPUSD")

### volume
- **Type**: `double`
- **Description**: Volume of the trade operation in lots

### price_open
- **Type**: `double`
- **Description**: Open price

### price_close
- **Type**: `double`
- **Description**: Close price

### profit
- **Type**: `double&` (output parameter)
- **Description**: Variable to receive the calculated profit value in the account currency

## Return Value

- **Type**: `bool`
- **Returns**: `true` if successful, `false` otherwise
- **Error handling**: Call `GetLastError()` to get error code if function fails

## Notes

- The estimated profit value depends on many factors and can differ in different market environments
- The value is returned in the account currency
- Useful for pre-evaluating potential profit/loss before entering a trade
- Only works with ORDER_TYPE_BUY and ORDER_TYPE_SELL

## Example

```mql5
#define VOLUME     1.0   // order volume
#define DEVIATION  100   // number of points before the close price

void OnStart()
{
   string currency_profit = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_PROFIT);
   double close_price = ChartPriceOnDropped();

   for(int i = 0; i <= ORDER_TYPE_SELL; i++)
   {
      ENUM_ORDER_TYPE order_type = (ENUM_ORDER_TYPE)i;
      double open_price = PriceOpenByOrderType(_Symbol, order_type);

      if(open_price == 0)
         continue;

      // If close price is zero, calculate it
      if(close_price == 0)
         close_price = (order_type == ORDER_TYPE_BUY ? open_price + DEVIATION * _Point : open_price - DEVIATION * _Point);

      // Calculate profit
      double profit = 0;
      ResetLastError();
      if(!OrderCalcProfit(order_type, _Symbol, VOLUME, open_price, close_price, profit))
      {
         Print("OrderCalcProfit() failed. Error ", GetLastError());
         continue;
      }

      // Print result
      PrintFormat("Estimated profit for %.2f %s position on %s with opening price of %.*f and closing price of %.*f: %.2f %s",
                  VOLUME, OrderTypeDescription(order_type), _Symbol,
                  _Digits, open_price, _Digits, close_price, profit, currency_profit);
   }
}

double PriceOpenByOrderType(const string symbol, const ENUM_ORDER_TYPE order_type)
{
   MqlTick tick = {};

   if(!SymbolInfoTick(symbol, tick))
   {
      Print("SymbolInfoTick() failed. Error ", GetLastError());
      return 0;
   }

   switch(order_type)
   {
      case ORDER_TYPE_BUY:  return(tick.ask);
      case ORDER_TYPE_SELL: return(tick.bid);
      default:              return(0);
   }
}

string OrderTypeDescription(const ENUM_ORDER_TYPE order_type)
{
   switch(order_type)
   {
      case ORDER_TYPE_BUY:  return("Buy");
      case ORDER_TYPE_SELL: return("Sell");
      default:              return("Unknown order type");
   }
}
```

## See Also

- [OrderCalcMargin()](./ordercalcmargin.md) - Calculate margin for a trade operation
- [OrderCheck()](./ordercheck.md) - Verify if there are enough funds for a trade operation
- [OrderSend()](./ordersend.md) - Send a trade request to the server
