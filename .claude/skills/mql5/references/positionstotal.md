---
title: PositionsTotal
source: https://www.mql5.com/en/docs/trading/positionstotal
fetched: 2025-02-01
---

# PositionsTotal

* [OrderCalcMargin](/en/docs/trading/ordercalcmargin "OrderCalcMargin")
  * [OrderCalcProfit](/en/docs/trading/ordercalcprofit "OrderCalcProfit")
  * [OrderCheck](/en/docs/trading/ordercheck "OrderCheck")
  * [OrderSend](/en/docs/trading/ordersend "OrderSend")
  * [OrderSendAsync](/en/docs/trading/ordersendasync "OrderSendAsync")
  * PositionsTotal
  * [PositionGetSymbol](/en/docs/trading/positiongetsymbol "PositionGetSymbol")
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


# PositionsTotal

Returns the number of open positions.

int PositionsTotal();  
---  
  
Return Value

Value of [int](/en/docs/basis/types/integer/integertypes) type.

Note

For the "netting" interpretation of positions ([ACCOUNT_MARGIN_MODE_RETAIL_NETTING](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer) and [ACCOUNT_MARGIN_MODE_EXCHANGE](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer)), only one [position](/en/docs/constants/tradingconstants/positionproperties) can exist for a [symbol](/en/docs/check/symbol) at any moment of time. This position is a result of one or more [deals](/en/docs/constants/tradingconstants/dealproperties). Do not confuse positions with valid [pending orders](/en/docs/constants/tradingconstants/orderproperties), which are also displayed on the Trading tab of the Toolbox window.

If individual positions are allowed ([ACCOUNT_MARGIN_MODE_RETAIL_HEDGING](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer)), multiple positions can be open for one symbol.

Example:

//+------------------------------------------------------------------+   
//| Script program start function |   
//+------------------------------------------------------------------+   
void OnStart()   
{   
//--- get and print the number of open positions on the account in the journal   
int total=PositionsTotal();   
Print("Number of open positions on account: ", total);   
/*   
result:   
Number of open positions on account: 2   
*/   
}  
---  
  
See also

[PositionGetSymbol()](/en/docs/trading/positiongetsymbol), [PositionSelect()](/en/docs/trading/positionselect), [Position Properties](/en/docs/constants/tradingconstants/positionproperties)

[OrderSendAsync](/en/docs/trading/ordersendasync "OrderSendAsync")

[PositionGetSymbol](/en/docs/trading/positiongetsymbol "PositionGetSymbol")
