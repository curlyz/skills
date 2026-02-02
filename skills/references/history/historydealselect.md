# HistoryDealSelect

Selects a deal in the history for further calling it through appropriate functions. Returns true if the function has been successfully completed. Returns false if the function has failed.

## Function Signature

```mql5
bool  HistoryDealSelect(
   ulong  ticket  // Deal ticket
   );
```

## Parameters

### ticket
- **Type**: `ulong`
- **Description**: Deal ticket

## Return Value

- **Type**: `bool`
- **Returns**: `true` if successful, `false` otherwise
- **Error handling**: Call `GetLastError()` to get error code if function fails

## Notes

- Selects a historical deal for further operations using HistoryDealGetDouble(), HistoryDealGetInteger(), HistoryDealGetString()
- The deal must exist in the trading history
- Commonly used in OnTradeTransaction() handler to process newly added deals
- Unlike HistoryDealGetTicket(), which selects by index, HistoryDealSelect() selects by ticket number

## Example

```mql5
#define TICKET  2620919264  // ticket of any known deal

long ExtTicket = TICKET;

// Expert TradeTransaction handler
void OnTradeTransaction(const MqlTradeTransaction& trans,
                        const MqlTradeRequest&      request,
                        const MqlTradeResult&       result)
{
   // If a transaction is adding a deal to history
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD)
   {
      // Select a deal by ticket, get its data and display the deal description in the journal
      HistoryDealSelectProcess(trans.deal);
   }
}

// Script program start function
void OnStart()
{
   // Select a deal by ticket, get its data and display the deal description in the journal
   HistoryDealSelectProcess(ExtTicket);
}

void HistoryDealSelectProcess(const ulong deal_ticket)
{
   // Select a historical deal by the ticket specified in deal_ticket
   ResetLastError();
   if(!HistoryDealSelect(deal_ticket))
   {
      PrintFormat("HistoryDealSelect(%I64u) failed. Error %d", deal_ticket, GetLastError());
      return;
   }

   // If a deal is successfully selected, get its data and display the deal description
   ENUM_DEAL_TYPE    deal_type   = (ENUM_DEAL_TYPE)HistoryDealGetInteger(ExtTicket, DEAL_TYPE);
   ENUM_DEAL_ENTRY   deal_entry  = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(ExtTicket, DEAL_ENTRY);
   ENUM_DEAL_REASON  deal_reason = (ENUM_DEAL_REASON)HistoryDealGetInteger(ExtTicket, DEAL_REASON);
   long              deal_time   = HistoryDealGetInteger(ExtTicket, DEAL_TIME_MSC);
   long              deal_order  = HistoryDealGetInteger(ExtTicket, DEAL_ORDER);
   long              deal_pos_id = HistoryDealGetInteger(ExtTicket, DEAL_POSITION_ID);
   string            deal_symbol = HistoryDealGetString(ExtTicket, DEAL_SYMBOL);
   double            deal_volume = HistoryDealGetDouble(ExtTicket, DEAL_VOLUME);
   double            deal_price  = HistoryDealGetDouble(ExtTicket, DEAL_PRICE);
   int               digits     = (int)SymbolInfoInteger(deal_symbol, SYMBOL_DIGITS);

   PrintFormat("(Position ID #%I64d) %s Deal %s %.2f %s #%I64u by order #%I64d at %.*f, %s",
               deal_pos_id, deal_symbol, DealEntryDescription(deal_entry), deal_volume,
               DealTypeDescription(deal_type), ExtTicket, deal_order, digits, deal_price,
               TimeMscToString(deal_time));
}

string DealTypeDescription(const ENUM_DEAL_TYPE type)
{
   switch(type)
   {
      case DEAL_TYPE_BUY:                      return("Buy");
      case DEAL_TYPE_SELL:                     return("Sell");
      case DEAL_TYPE_BALANCE:                  return("Balance");
      case DEAL_TYPE_CREDIT:                   return("Credit");
      case DEAL_TYPE_CHARGE:                   return("Additional charge");
      case DEAL_TYPE_CORRECTION:               return("Correction");
      case DEAL_TYPE_BONUS:                    return("Bonus");
      case DEAL_TYPE_COMMISSION:               return("Additional commission");
      case DEAL_TYPE_COMMISSION_DAILY:         return("Daily commission");
      case DEAL_TYPE_COMMISSION_MONTHLY:       return("Monthly commission");
      case DEAL_TYPE_COMMISSION_AGENT_DAILY:   return("Daily agent commission");
      case DEAL_TYPE_COMMISSION_AGENT_MONTHLY: return("Monthly agent commission");
      case DEAL_TYPE_INTEREST:                 return("Interest rate");
      case DEAL_TYPE_BUY_CANCELED:             return("Canceled buy deal");
      case DEAL_TYPE_SELL_CANCELED:            return("Canceled sell deal");
      case DEAL_DIVIDEND:                      return("Dividend operations");
      case DEAL_DIVIDEND_FRANKED:              return("Franked (non-taxable) dividend operations");
      case DEAL_TAX:                           return("Tax charges");
      default:                                 return("Unknown deal type: " + (string)type);
   }
}

string DealEntryDescription(const ENUM_DEAL_ENTRY entry)
{
   switch(entry)
   {
      case DEAL_ENTRY_IN:     return("In");
      case DEAL_ENTRY_OUT:    return("Out");
      case DEAL_ENTRY_INOUT:  return("Reverce");
      case DEAL_ENTRY_OUT_BY: return("Out by");
      case DEAL_ENTRY_STATE:  return("Status record");
      default:                return("Unknown deal entry: " + (string)entry);
   }
}

string TimeMscToString(const long time_msc, int flags = TIME_DATE|TIME_MINUTES|TIME_SECONDS)
{
   return(TimeToString(time_msc / 1000, flags) + "." + IntegerToString(time_msc % 1000, 3, '0'));
}
```

## See Also

- [HistoryDealGetTicket()](./historydealgetticket.md) - Select a deal by index
- [HistoryDealGetInteger()](./historydealgetinteger.md) - Get integer properties of a deal
- [HistoryDealGetDouble()](./historydealgetdouble.md) - Get double properties of a deal
- [HistoryDealGetString()](./historydealgetstring.md) - Get string properties of a deal
