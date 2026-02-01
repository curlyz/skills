---
title: PositionGetSymbol
source: https://www.mql5.com/en/docs/trading/positiongetsymbol
fetched: 2025-02-01
---

# PositionGetSymbol

* [OrderCalcMargin](/en/docs/trading/ordercalcmargin "OrderCalcMargin")
  * [OrderCalcProfit](/en/docs/trading/ordercalcprofit "OrderCalcProfit")
  * [OrderCheck](/en/docs/trading/ordercheck "OrderCheck")
  * [OrderSend](/en/docs/trading/ordersend "OrderSend")
  * [OrderSendAsync](/en/docs/trading/ordersendasync "OrderSendAsync")
  * [PositionsTotal](/en/docs/trading/positionstotal "PositionsTotal")
  * PositionGetSymbol
  * [PositionSelect](/en/docs/trading/positionselect "PositionSelect")
  * [PositionSelectByTicket](/en/docs/trading/positionselectbyticket "PositionSelectByTicket")
  * [PositionGetDouble](/en/docs/trading/positiongetdouble "PositionGetDouble")
  * [PositionGetInteger](/en/docs/trading/positiongetinteger "PositionGetInteger")
  * [PositionGetString](/en/docs/trading/positiongetstring "PositionGetString")
  * [PositionGetTicket](/en/docs/trading/positiongetticket "PositionGetTicket")
  * [OrdersTotal](/en/docs/trading/orderstotal "OrdersTotal")
  * [OrderGetTicket](/en/docs/trading/ordergetticket "OrderGetTicket")
  * [OrderSelect](/en/docs/trading/orderselect "OrderSelect")
  * [OrderGetDouble](/en/docs/trading/ordergetdouble "OrderGetDouble")
  * [OrderGetInteger](/en/docs/trading/ordergetinteger "OrderGetInteger")
  * [OrderGetString](/en/docs/trading/ordergetstring "OrderGetString")
  * [HistorySelect](/en/docs/trading/historyselect "HistorySelect")
  * [HistorySelectByPosition](/en/docs/trading/historyselectbyposition "HistorySelectByPosition")
  * [HistoryOrderSelect](/en/docs/trading/historyorderselect "HistoryOrderSelect")
  * [HistoryOrdersTotal](/en/docs/trading/historyorderstotal "HistoryOrdersTotal")
  * [HistoryOrderGetTicket](/en/docs/trading/historyordergetticket "HistoryOrderGetTicket")
  * [HistoryOrderGetDouble](/en/docs/trading/historyordergetdouble "HistoryOrderGetDouble")
  * [HistoryOrderGetInteger](/en/docs/trading/historyordergetinteger "HistoryOrderGetInteger")
  * [HistoryOrderGetString](/en/docs/trading/historyordergetstring "HistoryOrderGetString")
  * [HistoryDealSelect](/en/docs/trading/historydealselect "HistoryDealSelect")
  * [HistoryDealsTotal](/en/docs/trading/historydealstotal "HistoryDealsTotal")
  * [HistoryDealGetTicket](/en/docs/trading/historydealgetticket "HistoryDealGetTicket")
  * [HistoryDealGetDouble](/en/docs/trading/historydealgetdouble "HistoryDealGetDouble")
  * [HistoryDealGetInteger](/en/docs/trading/historydealgetinteger "HistoryDealGetInteger")
  * [HistoryDealGetString](/en/docs/trading/historydealgetstring "HistoryDealGetString")


# PositionGetSymbol

Returns the symbol corresponding to the open position and automatically selects the position for further working with it using functions [PositionGetDouble](/en/docs/trading/positiongetdouble), [PositionGetInteger](/en/docs/trading/positiongetinteger), [PositionGetString](/en/docs/trading/positiongetstring).

string PositionGetSymbol(   
int index // Number in the list of positions   
);  
---  
  
Parameters

index

[in] Number of the position in the list of open positions.

Return Value

Value of the [string](/en/docs/basis/types/stringconst) type. If the position was not found, an empty string will be returned. To get an [error code](/en/docs/constants/errorswarnings/errorcodes), call the [GetLastError()](/en/docs/check/getlasterror) function.

Note

For the "netting" interpretation of positions ([ACCOUNT_MARGIN_MODE_RETAIL_NETTING](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer) and [ACCOUNT_MARGIN_MODE_EXCHANGE](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer)), only one [position](/en/docs/constants/tradingconstants/positionproperties) can exist for a [symbol](/en/docs/check/symbol) at any moment of time. This position is a result of one or more [deals](/en/docs/constants/tradingconstants/dealproperties). Do not confuse positions with valid [pending orders](/en/docs/constants/tradingconstants/orderproperties), which are also displayed on the Trading tab of the Toolbox window.

If individual positions are allowed ([ACCOUNT_MARGIN_MODE_RETAIL_HEDGING](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer)), multiple positions can be open for one symbol.

Example:

//+------------------------------------------------------------------+   
//| Script program start function |   
//+------------------------------------------------------------------+   
void OnStart()   
{   
//--- get the number of open positions on the account   
int total=PositionsTotal();   
for(int i=0; i<total; i++)   
{   
//--- get position symbol by i loop index   
ResetLastError();   
string symbol=PositionGetSymbol(i);   
  
//--- if the position symbol is successfully received, then the position at the i index becomes selected automatically   
//--- and we can obtain its properties using PositionGetDouble, PositionGetInteger and PositionGetString   
if(symbol!="")   
{   
ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);   
PrintFormat("Position symbol at index %d: %s, position type: %s", i, symbol, StringSubstr(EnumToString(type), 14));   
}   
else   
{   
PrintFormat("PositionGetSymbol(%d) failed. Error %d", i, GetLastError());   
continue;   
}   
}   
/*   
result:   
Position symbol at index 0: GBPUSD, position type: SELL   
Position symbol at index 1: EURUSD, position type: BUY   
*/   
}  
---  
  
See also

[PositionsTotal()](/en/docs/trading/positionstotal), [PositionSelect()](/en/docs/trading/positionselect), [Position Properties](/en/docs/constants/tradingconstants/positionproperties)

[PositionsTotal](/en/docs/trading/positionstotal "PositionsTotal")

[PositionSelect](/en/docs/trading/positionselect "PositionSelect")
