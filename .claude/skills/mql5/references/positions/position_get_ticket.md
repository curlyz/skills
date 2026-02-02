---
title: PositionGetTicket
source: https://www.mql5.com/en/docs/trading/positiongetticket
fetched: 2025-02-01
---

# PositionGetTicket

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
  * PositionGetTicket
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


# PositionGetTicket

The function returns the ticket of a position with the specified index in the list of open positions and automatically selects the position to work with using functions [PositionGetDouble](/en/docs/trading/positiongetdouble), [PositionGetInteger](/en/docs/trading/positiongetinteger), [PositionGetString](/en/docs/trading/positiongetstring).

ulong PositionGetTicket(   
int index // The number of a position in the list   
);  
---  
  
Parameters

index

[in] The index of a position in the list of open positions, numeration starts with 0.

Return Value

The ticket of the position. Returns 0 if the function fails.

Note

For the "netting" interpretation of positions ([ACCOUNT_MARGIN_MODE_RETAIL_NETTING](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer) and [ACCOUNT_MARGIN_MODE_EXCHANGE](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer)), only one [position](/en/docs/constants/tradingconstants/positionproperties) can exist for a [symbol](/en/docs/check/symbol) at any moment of time. This position is a result of one or more [deals](/en/docs/constants/tradingconstants/dealproperties). Do not confuse positions with valid [pending orders](/en/docs/constants/tradingconstants/orderproperties), which are also displayed on the Trading tab of the Toolbox window.

If individual positions are allowed ([ACCOUNT_MARGIN_MODE_RETAIL_HEDGING](/en/docs/constants/environment_state/accountinformation#enum_account_info_integer)), multiple positions can be open for one symbol. 

To ensure receipt of fresh data about a position, it is recommended to call [PositionSelect()](/en/docs/trading/positionselect) right before referring to them.

Example:

//+------------------------------------------------------------------+   
//| Script program start function |   
//+------------------------------------------------------------------+   
void OnStart()   
{   
//--- in a loop by all account positions   
int total=PositionsTotal();   
for(int i=0; i<total; i++)   
{   
//--- get the ticket of the next position by automatically selecting a position to access its properties   
ulong ticket=PositionGetTicket(i);   
if(ticket==0)   
continue;   
  
//--- get the position type and display the description of the selected position to the journal   
string type=(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE ? "Buy" : "Sell");   
PrintFormat("[%d] Selected position %s #%I64u", i, type, ticket);   
}   
/*   
result:   
[0] Selected position Sell #2810802718   
[1] Selected position Buy #2810802919   
*/   
}  
---  
  
See also

[PositionGetSymbol()](/en/docs/trading/positiongetsymbol), [PositionSelect()](/en/docs/trading/positionselect), [Position Properties](/en/docs/constants/tradingconstants/positionproperties)

[PositionGetString](/en/docs/trading/positiongetstring "PositionGetString")

[OrdersTotal](/en/docs/trading/orderstotal "OrdersTotal")
