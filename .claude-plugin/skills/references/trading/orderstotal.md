# OrdersTotal

Returns the number of current orders.

## Function Signature

```mql5
int  OrdersTotal();
```

## Parameters

None

## Return Value

- **Type**: `int`
- **Returns**: Number of current pending orders

## Notes

- Do not confuse current pending orders with positions
  - An order is a request to conduct a transaction
  - A position is a result of one or more deals
- Both are displayed on the "Trade" tab of the "Toolbox" of the client terminal
- For the "netting" interpretation of positions (ACCOUNT_MARGIN_MODE_RETAIL_NETTING and ACCOUNT_MARGIN_MODE_EXCHANGE), only one position can exist for a symbol at any moment of time
- This position is a result of one or more deals
- Do not confuse positions with valid pending orders
- If individual positions are allowed (ACCOUNT_MARGIN_MODE_RETAIL_HEDGING), multiple positions can be open for one symbol

## Example

```mql5
void OnStart()
{
   // Get and print in the journal the number of active pending orders on the account
   int total = OrdersTotal();
   Print("Number of active pending orders on the account: ", total);
   /*
   result:
   Number of active pending orders on the account: 2
   */
}
```

## See Also

- [OrderSelect()](./orderselect.md) - Selects an order to work with
- [OrderGetTicket()](./ordergetticket.md) - Select an order by index in the list
- [PositionsTotal()](./positionstotal.md) - Returns the number of current positions
