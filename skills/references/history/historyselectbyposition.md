# HistorySelectByPosition

Retrieves the history of deals and orders having the specified position identifier.

## Function Signature

```mql5
bool  HistorySelectByPosition(
   ulong  position_id  // Position identifier
   );
```

## Parameters

### position_id
- **Type**: `ulong`
- **Description**: Position identifier that is set to every executed order and every deal

## Return Value

- **Type**: `bool`
- **Returns**: `true` if successful, `false` otherwise
- **Error handling**: Call `GetLastError()` to get error code if function fails

## Notes

- This function is useful for analyzing the complete history of a specific position
- After calling this function, you can use HistoryOrdersTotal() and HistoryDealsTotal() to get the number of orders and deals for the selected position
- The position ID is assigned to every order and deal associated with that position

## Example

```mql5
void OnStart()
{
   long  pos_id_array[];  // Array for storing position IDs

   // Request the entire history
   if(!HistorySelect(0, TimeCurrent()))
   {
      Print("HistorySelect() failed. Error ", GetLastError());
      return;
   }

   // Collect all Position IDs from pending orders only in the array
   int total = HistoryOrdersTotal();
   for(int i = 0; i < total; i++)
   {
      ulong ticket = HistoryOrderGetTicket(i);
      if(ticket == 0)
         continue;

      ENUM_ORDER_TYPE type    = (ENUM_ORDER_TYPE)HistoryOrderGetInteger(ticket, ORDER_TYPE);
      long             pos_id  = HistoryOrderGetInteger(ticket, ORDER_POSITION_ID);

      if(type <= ORDER_TYPE_SELL || pos_id == 0)
         continue;

      int size = ArraySize(pos_id_array);
      if(ArrayResize(pos_id_array, size + 1) == size + 1)
         pos_id_array[size] = pos_id;
   }

   // By list of position IDs in the array
   total = ArraySize(pos_id_array);
   for(int i = 0; i < total; i++)
   {
      // Print the header, as well as the position order and deal list
      long position_id = pos_id_array[i];
      Print("List of orders and deals for position with ID: ", position_id);
      HistorySelectByPositionProcess(position_id);
   }
}

bool HistorySelectByPositionProcess(const long position_id)
{
   // Request the history of deals and orders having the specified position ID
   if(!HistorySelectByPosition(position_id))
   {
      PrintFormat("HistorySelectByPosition(%I64d) failed. Error %d", position_id, GetLastError());
      return(false);
   }

   // Print a list of position orders
   int orders_total = HistoryOrdersTotal();
   for(int i = 0; i < orders_total; i++)
   {
      ulong ticket = HistoryOrderGetTicket(i);
      if(ticket == 0)
         continue;

      ENUM_ORDER_TYPE order_type = (ENUM_ORDER_TYPE)HistoryOrderGetInteger(ticket, ORDER_TYPE);
      PrintFormat("  [%d] Order %s #%I64u", i, OrderTypeDescription(order_type), ticket);
   }

   // Print a list of position deals in the journal
   int deals_total = HistoryDealsTotal();
   for(int i = 0; i < deals_total; i++)
   {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0)
         continue;

      ENUM_DEAL_ENTRY deal_entry = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(ticket, DEAL_ENTRY);
      ENUM_DEAL_TYPE  deal_type  = (ENUM_DEAL_TYPE)HistoryDealGetInteger(ticket, DEAL_TYPE);

      if(deal_type != DEAL_TYPE_BUY && deal_type != DEAL_TYPE_SELL)
         continue;

      PrintFormat("  [%d] Entry %s Deal %s #%I64u", i,
                  DealEntryDescription(deal_entry), DealTypeDescription(deal_type), ticket);
   }

   return(true);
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

string DealTypeDescription(const ENUM_DEAL_TYPE type)
{
   switch(type)
   {
      case DEAL_TYPE_BUY:  return("Buy");
      case DEAL_TYPE_SELL: return("Sell");
      default:             return("Unknown deal type: " + (string)type);
   }
}

string DealEntryDescription(const ENUM_DEAL_ENTRY entry)
{
   switch(entry)
   {
      case DEAL_ENTRY_IN:     return("In");
      case DEAL_ENTRY_OUT:    return("Out");
      case DEAL_ENTRY_INOUT:  return("InOut");
      case DEAL_ENTRY_OUT_BY: return("Out by");
      case DEAL_ENTRY_STATE:  return("Status record");
      default:                return("Unknown deal entry: " + (string)entry);
   }
}
```

## See Also

- [HistorySelect()](./historyselect.md) - Selects history for a specified time interval
- [HistoryOrderGetTicket()](./historyordergetticket.md) - Returns historical order ticket
- [HistoryDealGetTicket()](./historydealgetticket.md) - Returns historical deal ticket
