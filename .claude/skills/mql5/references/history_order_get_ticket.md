---
title: HistoryOrderGetTicket
source: https://www.mql5.com/en/docs/trading/historyordergetticket
fetched: 2025-02-01
---

# HistoryOrderGetTicket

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
  * [HistoryOrdersTotal](/en/docs/trading/historyorderstotal "HistoryOrdersTotal")
  * HistoryOrderGetTicket
  * [HistoryOrderGetDouble](/en/docs/trading/historyordergetdouble "HistoryOrderGetDouble")
  * [HistoryOrderGetInteger](/en/docs/trading/historyordergetinteger "HistoryOrderGetInteger")
  * [HistoryOrderGetString](/en/docs/trading/historyordergetstring "HistoryOrderGetString")
  * [HistoryDealSelect](/en/docs/trading/historydealselect "HistoryDealSelect")
  * [HistoryDealsTotal](/en/docs/trading/historydealstotal "HistoryDealsTotal")
  * [HistoryDealGetTicket](/en/docs/trading/historydealgetticket "HistoryDealGetTicket")
  * [HistoryDealGetDouble](/en/docs/trading/historydealgetdouble "HistoryDealGetDouble")
  * [HistoryDealGetInteger](/en/docs/trading/historydealgetinteger "HistoryDealGetInteger")
  * [HistoryDealGetString](/en/docs/trading/historydealgetstring "HistoryDealGetString")


# HistoryOrderGetTicket

Return the ticket of a corresponding order in the history. Prior to calling HistoryOrderGetTicket(), first it is necessary to receive the history of deals and orders using the [HistorySelect()](/en/docs/trading/historyselect) or [HistorySelectByPosition()](/en/docs/trading/historyselectbyposition) function.

ulong HistoryOrderGetTicket(   
int index // Number in the list of orders   
);  
---  
  
Parameters

index

[in] Number of the order in the list of orders.

Return Value

Value of the [ulong](/en/docs/basis/types/integer/integertypes) type. If the function fails, 0 is returned.

Note

Do not confuse orders of a trading history with current [pending orders](/en/docs/trading/orderstotal) that appear on the "Trade" tab of the "Toolbox" bar. The list of [orders](/en/docs/constants/tradingconstants/orderproperties) that were canceled or have led to a transaction, can be viewed in the "History" tab of "Toolbox" of the client terminal.

Example:

void OnStart()   
{   
datetime from=0;   
datetime to=TimeCurrent();   
//--- request the entire history   
HistorySelect(from,to);   
//--- variables for returning values from order properties   
ulong ticket;   
double open_price;   
double initial_volume;   
datetime time_setup;   
datetime time_done;   
string symbol;   
string type;   
long order_magic;   
long positionID;   
//--- number of current pending orders   
uint total=HistoryOrdersTotal();   
//--- go through orders in a loop   
for(uint i=0;i<total;i++)   
{   
//--- return order ticket by its position in the list   
if((ticket=HistoryOrderGetTicket(i))>0)   
{   
//--- return order properties   
open_price =HistoryOrderGetDouble(ticket,ORDER_PRICE_OPEN);   
time_setup =(datetime)HistoryOrderGetInteger(ticket,ORDER_TIME_SETUP);   
time_done =(datetime)HistoryOrderGetInteger(ticket,ORDER_TIME_DONE);   
symbol =HistoryOrderGetString(ticket,ORDER_SYMBOL);   
order_magic =HistoryOrderGetInteger(ticket,ORDER_MAGIC);   
positionID =HistoryOrderGetInteger(ticket,ORDER_POSITION_ID);   
initial_volume=HistoryOrderGetDouble(ticket,ORDER_VOLUME_INITIAL);   
type =GetOrderType(HistoryOrderGetInteger(ticket,ORDER_TYPE));   
//--- prepare and show information about the order   
printf("#ticket %d %s %G %s at %G was set up at %s => done at %s, pos ID=%d",   
ticket, // order ticket   
type, // type   
initial_volume, // placed volume   
symbol, // symbol   
open_price, // specified open price   
TimeToString(time_setup),// time of order placing   
TimeToString(time_done), // time of order execution or deletion   
positionID // ID of a position , to which the deal of the order is included   
);   
}   
}   
//---   
}   
//+------------------------------------------------------------------+   
//| Returns the string name of the order type |   
//+------------------------------------------------------------------+   
string GetOrderType(long type)   
{   
string str_type="unknown operation";   
switch(type)   
{   
case (ORDER_TYPE_BUY): return("buy");   
case (ORDER_TYPE_SELL): return("sell");   
case (ORDER_TYPE_BUY_LIMIT): return("buy limit");   
case (ORDER_TYPE_SELL_LIMIT): return("sell limit");   
case (ORDER_TYPE_BUY_STOP): return("buy stop");   
case (ORDER_TYPE_SELL_STOP): return("sell stop");   
case (ORDER_TYPE_BUY_STOP_LIMIT): return("buy stop limit");   
case (ORDER_TYPE_SELL_STOP_LIMIT):return("sell stop limit");   
}   
return(str_type);   
}  
---  
  
See also

[HistorySelect()](/en/docs/trading/historyselect), [HistoryOrdersTotal()](/en/docs/trading/historyorderstotal), [HistoryOrderSelect()](/en/docs/trading/historyorderselect), [Order Properties](/en/docs/constants/tradingconstants/orderproperties)

[HistoryOrdersTotal](/en/docs/trading/historyorderstotal "HistoryOrdersTotal")

[HistoryOrderGetDouble](/en/docs/trading/historyordergetdouble "HistoryOrderGetDouble")
