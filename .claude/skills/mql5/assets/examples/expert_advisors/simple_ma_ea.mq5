//+------------------------------------------------------------------+
//|                                               SimpleMA_CrossEA.mq5 |
//|                                    Source: MQL5 Article #100     |
//|                        Step-By-Step Guide to writing an Expert   |
//|                        Advisor in MQL5 for Beginners             |
//|                                                                  |
//|  Description: Simple Expert Advisor that trades when price       |
//|               crosses above/below a Moving Average.              |
//|               Uses ADX for trend confirmation.                   |
//|                                                                  |
//|  Original Source: https://www.mql5.com/en/articles/100           |
//+------------------------------------------------------------------+
#property copyright "MQL5 Community"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict

#include <Trade\Trade.mqh>

//--- Input Parameters
input int      StopLoss=30;       // Stop Loss in points
input int      TakeProfit=100;    // Take Profit in points
input int      ADX_Period=8;      // ADX Period
input int      MA_Period=8;       // Moving Average Period
input int      EA_Magic=12345;    // EA Magic Number
input double   Adx_Min=22.0;      // Minimum ADX Value
input double   Lot=0.1;           // Trading Lot Size

//--- Global Variables
int adxHandle;                    // ADX indicator handle
int maHandle;                     // Moving Average indicator handle
double plsDI[], minDI[], adxVal[]; // ADX buffer arrays
double maVal[];                   // Moving Average buffer array
double p_close;                   // Close price of monitored bar
int STP, TKP;                     // Adjusted Stop Loss & Take Profit

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   // Create indicator handles
   adxHandle=iADX(NULL,0,ADX_Period);
   maHandle=iMA(_Symbol,_Period,MA_Period,0,MODE_EMA,PRICE_CLOSE);

   // Check for handle creation errors
   if(adxHandle<0 || maHandle<0)
     {
      Alert("Error Creating Handles for indicators - error: ",GetLastError(),"!!");
      return(INIT_FAILED);
     }

   // Adjust SL/TP for 3/5 digit brokers
   STP = StopLoss;
   TKP = TakeProfit;
   if(_Digits==5 || _Digits==3)
     {
      STP = STP*10;
      TKP = TKP*10;
     }

   Print("EA initialized successfully");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   // Release indicator handles
   if(adxHandle!=INVALID_HANDLE) IndicatorRelease(adxHandle);
   if(maHandle!=INVALID_HANDLE) IndicatorRelease(maHandle);

   Print("EA deinitialized");
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   // Check if we have enough bars
   if(Bars(_Symbol,_Period)<60)
     {
      Alert("We have less than 60 bars, EA will now exit!!");
      return;
     }

   // New bar detection
   static datetime Old_Time;
   datetime New_Time[1];
   bool IsNewBar=false;

   int copied=CopyTime(_Symbol,_Period,0,1,New_Time);
   if(copied>0)
     {
      if(Old_Time!=New_Time[0])
        {
         IsNewBar=true;
         if(MQL5InfoInteger(MQL5_DEBUGGING))
            Print("We have new bar here ",New_Time[0]," old time was ",Old_Time);
         Old_Time=New_Time[0];
        }
     }
   else
     {
      Alert("Error in copying historical times data, error =",GetLastError());
      ResetLastError();
      return;
     }

   if(IsNewBar==false)
     {
      return;
     }

   // Define arrays and structures
   MqlTick latest_price;
   MqlRates mrate[];
   ZeroMemory(latest_price);

   // Set arrays as series
   ArraySetAsSeries(mrate,true);
   ArraySetAsSeries(plsDI,true);
   ArraySetAsSeries(minDI,true);
   ArraySetAsSeries(adxVal,true);
   ArraySetAsSeries(maVal,true);

   // Get latest price
   if(!SymbolInfoTick(_Symbol,latest_price))
     {
      Alert("Error getting the latest price quote - error:",GetLastError(),"!!");
      return;
     }

   // Copy price data
   if(CopyRates(_Symbol,_Period,0,3,mrate)<0)
     {
      Alert("Error copying rates/history data - error:",GetLastError(),"!!");
      return;
     }

   // Copy indicator buffers
   if(CopyBuffer(adxHandle,0,0,3,adxVal)<0 || CopyBuffer(adxHandle,1,0,3,plsDI)<0
      || CopyBuffer(adxHandle,2,0,3,minDI)<0)
     {
      Alert("Error copying ADX indicator Buffers - error:",GetLastError(),"!!");
      return;
     }
   if(CopyBuffer(maHandle,0,0,3,maVal)<0)
     {
      Alert("Error copying Moving Average indicator buffer - error:",GetLastError());
      return;
     }

   // Check if we already have positions opened
   bool Buy_opened=false;
   bool Sell_opened=false;

   if(PositionSelect(_Symbol)==true)
     {
      if(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY)
        {
         Buy_opened=true;
        }
      else if(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_SELL)
        {
         Sell_opened=true;
        }
     }

   // Store close price
   p_close=mrate[1].close;

   //--- BUY CONDITIONS ---
   bool Buy_Condition_1 = (maVal[0]>maVal[1]) && (maVal[1]>maVal[2]);
   bool Buy_Condition_2 = (p_close > maVal[1]);
   bool Buy_Condition_3 = (adxVal[0]>Adx_Min);
   bool Buy_Condition_4 = (plsDI[0]>minDI[0]);

   if(Buy_Condition_1 && Buy_Condition_2)
     {
      if(Buy_Condition_3 && Buy_Condition_4)
        {
         if(Buy_opened)
           {
            Alert("We already have a Buy Position!!!");
            return;
           }

         // Create trade object
         CTrade trade;

         // Set trade parameters
         double ask=NormalizeDouble(latest_price.ask,_Digits);
         double sl=NormalizeDouble(latest_price.ask - STP*_Point,_Digits);
         double tp=NormalizeDouble(latest_price.ask + TKP*_Point,_Digits);

         // Execute buy trade
         if(trade.Buy(Lot,_Symbol,ask,sl,tp,MA_Cross_EA))
           {
            Print("Buy order executed successfully. Ticket: ",trade.ResultOrder());
           }
         else
           {
            Print("Buy order failed. Error: ",GetLastError());
           }
        }
     }

   //--- SELL CONDITIONS ---
   bool Sell_Condition_1 = (maVal[0]<maVal[1]) && (maVal[1]<maVal[2]);
   bool Sell_Condition_2 = (p_close < maVal[1]);
   bool Sell_Condition_3 = (adxVal[0]>Adx_Min);
   bool Sell_Condition_4 = (plsDI[0]<minDI[0]);

   if(Sell_Condition_1 && Sell_Condition_2)
     {
      if(Sell_Condition_3 && Sell_Condition_4)
        {
         if(Sell_opened)
           {
            Alert("We already have a Sell position!!!");
            return;
           }

         // Create trade object
         CTrade trade;

         // Set trade parameters
         double bid=NormalizeDouble(latest_price.bid,_Digits);
         double sl=NormalizeDouble(latest_price.bid + STP*_Point,_Digits);
         double tp=NormalizeDouble(latest_price.bid - TKP*_Point,_Digits);

         // Execute sell trade
         if(trade.Sell(Lot,_Symbol,bid,sl,tp,MA_Cross_EA))
           {
            Print("Sell order executed successfully. Ticket: ",trade.ResultOrder());
           }
         else
           {
            Print("Sell order failed. Error: ",GetLastError());
           }
        }
     }
  }
//+------------------------------------------------------------------+
