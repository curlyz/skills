//+------------------------------------------------------------------+
//|                                                    ExpertAdvisor.mq5 |
//|                                   Copyright 2025, Your Name Here   |
//|                                       https://www.yourwebsite.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Your Name Here"
#property link      "https://www.yourwebsite.com"
#property version   "1.00"
#property strict

#include <Trade/Trade.mqh>

//--- Input parameters
input group "Trade Settings"
input double   InpLotSize      = 0.1;      // Lot Size
input int      InpStopLoss     = 50;       // Stop Loss (points)
input int      InpTakeProfit   = 100;      // Take Profit (points)
input int      InpMagicNumber  = 12345;    // Magic Number
input int      InpSlippage     = 3;        // Max Slippage (points)

input group "Indicator Settings"
input int      InpFastMAPeriod = 10;       // Fast MA Period
input int      InpSlowMAPeriod = 20;       // Slow MA Period
input ENUM_MA_METHOD InpMAMethod = MODE_SMA; // MA Method

input group "Trailing Stop"
input bool     InpUseTrailing = false;    // Use Trailing Stop
input int      InpTrailingStop = 30;       // Trailing Stop (points)
input int      InpTrailingStep = 10;       // Trailing Step (points)

//--- Global variables
CTrade         trade;
int            fastMAHandle;
int            slowMAHandle;
double         fastMABuffer[];
double         slowMABuffer[];
datetime       lastTradeTime = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                     |
//+------------------------------------------------------------------+
int OnInit()
{
   //--- Set trade parameters
   trade.SetExpertMagicNumber(InpMagicNumber);
   trade.SetDeviationInPoints(InpSlippage);
   trade.SetTypeFilling(ORDER_FILLING_IOC);

   //--- Validate inputs
   if(InpLotSize <= 0)
   {
      Print("Error: Invalid lot size");
      return INIT_PARAMETERS_INCORRECT;
   }

   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
   {
      Print("Error: Trading not allowed");
      return INIT_FAILED;
   }

   //--- Initialize indicators
   fastMAHandle = iMA(_Symbol, PERIOD_CURRENT, InpFastMAPeriod, 0, InpMAMethod, PRICE_CLOSE);
   slowMAHandle = iMA(_Symbol, PERIOD_CURRENT, InpSlowMAPeriod, 0, InpMAMethod, PRICE_CLOSE);

   if(fastMAHandle == INVALID_HANDLE || slowMAHandle == INVALID_HANDLE)
   {
      Print("Error: Failed to create indicator handles");
      return INIT_FAILED;
   }

   //--- Set array as series (index 0 = current bar)
   ArraySetAsSeries(fastMABuffer, true);
   ArraySetAsSeries(slowMABuffer, true);

   Print("Expert Advisor initialized successfully");
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                   |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   //--- Release indicator handles
   if(fastMAHandle != INVALID_HANDLE) IndicatorRelease(fastMAHandle);
   if(slowMAHandle != INVALID_HANDLE) IndicatorRelease(slowMAHandle);

   Print("Expert Advisor deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                               |
//+------------------------------------------------------------------+
void OnTick()
{
   //--- Check if new bar
   if(!IsNewBar())
      return;

   //--- Copy indicator values
   if(CopyBuffer(fastMAHandle, 0, 0, 3, fastMABuffer) < 0 ||
      CopyBuffer(slowMAHandle, 0, 0, 3, slowMABuffer) < 0)
   {
      Print("Error: Failed to copy indicator buffers");
      return;
   }

   //--- Trailing stop logic
   if(InpUseTrailing)
      CheckTrailingStop();

   //--- Check for trading signals
   if(IsBuySignal())
   {
      OpenBuyPosition();
   }
   else if(IsSellSignal())
   {
      OpenSellPosition();
   }
}

//+------------------------------------------------------------------+
//| Check if this is a new bar                                         |
//+------------------------------------------------------------------+
bool IsNewBar()
{
   datetime currentBarTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(currentBarTime == lastTradeTime)
      return false;

   lastTradeTime = currentBarTime;
   return true;
}

//+------------------------------------------------------------------+
//| Check for buy signal                                              |
//+------------------------------------------------------------------+
bool IsBuySignal()
{
   //--- Crossover: Fast MA crosses above Slow MA
   return (fastMABuffer[1] <= slowMABuffer[1] && fastMABuffer[0] > slowMABuffer[0]);
}

//+------------------------------------------------------------------+
//| Check for sell signal                                             |
//+------------------------------------------------------------------+
bool IsSellSignal()
{
   //--- Crossover: Fast MA crosses below Slow MA
   return (fastMABuffer[1] >= slowMABuffer[1] && fastMABuffer[0] < slowMABuffer[0]);
}

//+------------------------------------------------------------------+
//| Open buy position                                                  |
//+------------------------------------------------------------------+
void OpenBuyPosition()
{
   //--- Check if we already have a position
   if(HasOpenPosition(POSITION_TYPE_BUY))
      return;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double sl = ask - InpStopLoss * _Point;
   double tp = ask + InpTakeProfit * _Point;

   if(trade.Buy(InpLotSize, _Symbol, ask, sl, tp, "EA Buy"))
   {
      Print("Buy position opened successfully");
   }
   else
   {
      Print("Error opening buy position: ", GetLastError());
   }
}

//+------------------------------------------------------------------+
//| Open sell position                                                 |
//+------------------------------------------------------------------+
void OpenSellPosition()
{
   //--- Check if we already have a position
   if(HasOpenPosition(POSITION_TYPE_SELL))
      return;

   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double sl = bid + InpStopLoss * _Point;
   double tp = bid - InpTakeProfit * _Point;

   if(trade.Sell(InpLotSize, _Symbol, bid, sl, tp, "EA Sell"))
   {
      Print("Sell position opened successfully");
   }
   else
   {
      Print("Error opening sell position: ", GetLastError());
   }
}

//+------------------------------------------------------------------+
//| Check if we have an open position                                  |
//+------------------------------------------------------------------+
bool HasOpenPosition(ENUM_POSITION_TYPE posType)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == InpMagicNumber &&
            PositionGetInteger(POSITION_TYPE) == posType)
         {
            return true;
         }
      }
   }
   return false;
}

//+------------------------------------------------------------------+
//| Trailing stop logic                                                |
//+------------------------------------------------------------------+
void CheckTrailingStop()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         if(PositionGetString(POSITION_SYMBOL) != _Symbol ||
            PositionGetInteger(POSITION_MAGIC) != InpMagicNumber)
            continue;

         double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
         double currentSL = PositionGetDouble(POSITION_SL);
         ulong ticket = PositionGetInteger(POSITION_TICKET);
         ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

         if(posType == POSITION_TYPE_BUY)
         {
            double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
            double newSL = bid - InpTrailingStop * _Point;

            if(newSL > currentSL + InpTrailingStep * _Point && newSL > openPrice)
            {
               if(trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP)))
                  Print("Trailing stop updated for buy position #", ticket);
            }
         }
         else if(posType == POSITION_TYPE_SELL)
         {
            double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
            double newSL = ask + InpTrailingStop * _Point;

            if((currentSL == 0 || newSL < currentSL - InpTrailingStep * _Point) && newSL < openPrice)
            {
               if(trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP)))
                  Print("Trailing stop updated for sell position #", ticket);
            }
         }
      }
   }
}
//+------------------------------------------------------------------+
