# OrderCheck

Checks if there are enough money to execute a required trade operation. The check results are placed to the fields of the MqlTradeCheckResult structure.

## Function Signature

```mql5
bool  OrderCheck(
   const MqlTradeRequest&  request,  // Trade request structure
   MqlTradeCheckResult&     result    // Check result structure
   );
```

## Parameters

### request
- **Type**: `const MqlTradeRequest&`
- **Description**: Pointer to the structure of the MqlTradeRequest type, which describes the required trade action

### result
- **Type**: `MqlTradeCheckResult&`
- **Description**: Pointer to the structure of the MqlTradeCheckResult type, to which the check result will be placed

## MqlTradeCheckResult Structure

```mql5
struct MqlTradeCheckResult
{
   uint    retcode;        // Return code
   double  balance;        // Balance after operation execution
   double  equity;         // Equity after operation execution
   double  profit;         // Floating profit after operation execution
   double  margin;         // Margin required for the operation
   double  margin_free;    // Free margin after operation execution
   double  margin_level;   // Margin level after operation execution
   string  comment;        // Comment to the return code (error description)
};
```

## Return Value

- **Type**: `bool`
- **Returns**: `true` if successful, `false` otherwise

## Notes

- The function validates the trade request before actually sending it to the server
- Populates the MqlTradeCheckResult structure with detailed information about the potential trade
- Useful for pre-checking if sufficient funds exist and validating trade parameters
- Common return codes:
  - 0: Success
  - 10004: Request already processed
  - 10013: Invalid order
  - 10014: Invalid volume
  - 10015: Invalid price
  - 10016: Invalid stops
  - 10018: Trade disabled
  - 10027: AutoTrading disabled by client

## Example

```mql5
#define DEVIATION     5              // allowed deviation from the price
#define VOLUME        1.0            // order volume
#define EXPERT_MAGIC  123            // MagicNumber
#define DIRECTION     ORDER_TYPE_BUY // opened position direction

void OnStart()
{
   MqlTradeRequest     request = {};
   MqlTradeCheckResult check    = {};
   MqlTradeResult       result   = {};

   // Prepare trade request parameters
   PrepareRequest(_Symbol, DIRECTION, VOLUME, request);

   // Check trade request parameters
   ResetLastError();
   bool res = OrderCheck(request, check);
   if(!res)
   {
      PrintFormat("Trade request verification completed with error %d\nServer retcode: %u, comment: %s",
                  GetLastError(), check.retcode, check.comment);
      return;
   }

   // Trade request check was successful - display the verification results
   Print("Trade request verification completed successfully");
   MqlTradeCheckResultPrint(check, 14);

   // Send a trade request
   if(!OrderSend(request, result))
      Print("OrderSend error ", GetLastError());

   // Information about the operation
   PrintFormat("Trade request result: retcode=%u, deal=%I64u, order=%I64u",
               result.retcode, result.deal, result.order);
}

void PrepareRequest(const string symbol, const ENUM_ORDER_TYPE order_type,
                    const double volume, MqlTradeRequest &request)
{
   ENUM_ORDER_TYPE type = (DIRECTION != ORDER_TYPE_BUY ? ORDER_TYPE_SELL : DIRECTION);
   double price = (DIRECTION == ORDER_TYPE_BUY ? SymbolInfoDouble(Symbol(), SYMBOL_ASK) : SymbolInfoDouble(Symbol(), SYMBOL_BID));

   request.action    = TRADE_ACTION_DEAL;
   request.symbol    = symbol;
   request.volume    = volume;
   request.type      = type;
   request.price     = price;
   request.deviation = DEVIATION;
   request.magic     = EXPERT_MAGIC;
}

void MqlTradeCheckResultPrint(const MqlTradeCheckResult &check, const uint header_width=0)
{
   string currency = AccountInfoString(ACCOUNT_CURRENCY);
   int    digits  = (int)AccountInfoInteger(ACCOUNT_CURRENCY_DIGITS);
   string header  = "";
   uint   w       = 0;

   header = "Retcode:";
   w = (header_width == 0 ? header.Length() + 1 : header_width);
   PrintFormat("%-*s%-u", w, header, check.retcode);

   header = "Balance:";
   w = (header_width == 0 ? header.Length() + 1 : header_width);
   PrintFormat("%-*s%-.*f %s", w, header, digits, check.balance, currency);

   header = "Equity:";
   w = (header_width == 0 ? header.Length() + 1 : header_width);
   PrintFormat("%-*s%-.*f %s", w, header, digits, check.equity, currency);

   header = "Margin:";
   w = (header_width == 0 ? header.Length() + 1 : header_width);
   PrintFormat("%-*s%-.*f %s", w, header, digits, check.margin, currency);

   header = "Margin free:";
   w = (header_width == 0 ? header.Length() + 1 : header_width);
   PrintFormat("%-*s%-.*f %s", w, header, digits, check.margin_free, currency);

   header = "Margin level:";
   w = (header_width == 0 ? header.Length() + 1 : header_width);
   PrintFormat("%-*s%-.2f %%", w, header, check.margin_level);

   header = "Comment:";
   w = (header_width == 0 ? header.Length() + 1 : header_width);
   PrintFormat("%-*s%-s", w, header, check.comment);
}
```

## See Also

- [OrderSend()](./ordersend.md) - Send a trade request to the server
- [OrderCalcMargin()](./ordercalcmargin.md) - Calculate margin for a trade operation
- [OrderCalcProfit()](./ordercalcprofit.md) - Calculate profit for a trade operation
