---
title: HistoryOrdersTotal
source: https://www.mql5.com/en/docs/trading/historyorderstotal
fetched: 2025-02-01
---

# HistoryOrdersTotal

* [OrderCalcMargin](/en/docs/trading/ordercalcmargin "OrderCalcMargin")
  * [OrderCalcProfit](/en/docs/trading/ordercalcprofit "OrderCalcProfit")
  * [OrderCheck](/en/docs/trading/ordercheck "OrderCheck")
  * [OrderSend](/en/docs/trading/ordersend "OrderSend")
  * [OrderSendAsync](/en/docs/trading/ordersendasync "OrderSendAsync")
  * [PositionsTotal](/en/docs/trading/positionstotal "PositionsTotal")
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
  * HistoryOrdersTotal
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


# HistoryOrdersTotal

Returns the number of orders in the history. Prior to calling HistoryOrdersTotal(), first it is necessary to receive the history of deals and orders using the [HistorySelect()](/en/docs/trading/historyselect) or [HistorySelectByPosition()](/en/docs/trading/historyselectbyposition) function.

int HistoryOrdersTotal();  
---  
  
Return Value

Value of the [int](/en/docs/basis/types/integer/integertypes) type.

Note

Do not confuse orders of a trading history with current [pending orders](/en/docs/trading/orderstotal) that appear on the "Trade" tab of the "Toolbox" bar. The list of [orders](/en/docs/constants/tradingconstants/orderproperties) that were canceled or have led to a transaction, can be viewed in the "History" tab of "Toolbox" of the client terminal.

Example:

//+------------------------------------------------------------------+   
//| Script program start function |   
//+------------------------------------------------------------------+   
void OnStart()   
{   
//--- request all the existing history on the account   
if(!HistorySelect(0, TimeCurrent()))   
{   
Print("HistorySelect() failed. Error ", GetLastError());   
return;   
}   
  
//--- get the number of orders in the list and display it in the journal   
int total=HistoryOrdersTotal();   
Print("Number of historical orders on the account: ", total);   
/*   
result:   
Number of historical orders on the account: 496   
*/   
}  
---  
  
See also

[HistorySelect()](/en/docs/trading/historyselect), [HistoryOrderSelect()](/en/docs/trading/historyorderselect), [HistoryOrderGetTicket()](/en/docs/trading/historyordergetticket), [Order Properties](/en/docs/constants/tradingconstants/orderproperties)

[HistoryOrderSelect](/en/docs/trading/historyorderselect "HistoryOrderSelect")

[HistoryOrderGetTicket](/en/docs/trading/historyordergetticket "HistoryOrderGetTicket")
