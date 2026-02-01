//+------------------------------------------------------------------+
//|                                           CustomIndicator.mq5      |
//|                                   Copyright 2025, Your Name Here  |
//|                                       https://www.yourwebsite.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Your Name Here"
#property link      "https://www.yourwebsite.com"
#property version   "1.00"
#property strict
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   2

//--- Plot 1: Main Line
#property indicator_label1  "Main Line"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Plot 2: Signal Line
#property indicator_label2  "Signal Line"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1

//--- Input parameters
input group "Indicator Settings"
input int      InpMAPeriod    = 14;       // MA Period
input ENUM_MA_METHOD InpMAMethod = MODE_SMA; // MA Method
input ENUM_APPLIED_PRICE InpAppliedPrice = PRICE_CLOSE; // Applied Price

//--- Indicator buffers
double         MainBuffer[];
double         SignalBuffer[];
double         TempBuffer[];

//--- Indicator handles
int            maHandle;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                            |
//+------------------------------------------------------------------+
int OnInit()
{
   //--- Set indicator buffers
   SetIndexBuffer(0, MainBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, SignalBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, TempBuffer, INDICATOR_CALCULATIONS);

   //--- Set arrays as series
   ArraySetAsSeries(MainBuffer, true);
   ArraySetAsSeries(SignalBuffer, true);
   ArraySetAsSeries(TempBuffer, true);

   //--- Set indicator labels
   PlotIndexSetString(0, PLOT_LABEL, "Main(" + IntegerToString(InpMAPeriod) + ")");
   PlotIndexSetString(1, PLOT_LABEL, "Signal");

   //--- Set plot line styles
   PlotIndexSetInteger(0, PLOT_LINE_STYLE, STYLE_SOLID);
   PlotIndexSetInteger(1, PLOT_LINE_STYLE, STYLE_SOLID);

   //--- Initialize indicator handle
   maHandle = iMA(_Symbol, PERIOD_CURRENT, InpMAPeriod, 0, InpMAMethod, InpAppliedPrice);

   if(maHandle == INVALID_HANDLE)
   {
      Print("Error: Failed to create MA indicator handle");
      return INIT_FAILED;
   }

   Print("Custom indicator initialized successfully");
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   //--- Release indicator handle
   if(maHandle != INVALID_HANDLE)
      IndicatorRelease(maHandle);

   Print("Custom indicator deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                                |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   //--- Check for minimum bars
   if(rates_total < InpMAPeriod)
   {
      // Not enough data yet
      return 0;
   }

   //--- Set arrays as series
   ArraySetAsSeries(time, true);
   ArraySetAsSeries(close, true);

   //--- Copy MA values to temp buffer
   int copied = CopyBuffer(maHandle, 0, 0, rates_total, TempBuffer);
   if(copied <= 0)
   {
      int error = GetLastError();
      if(error != 0)  // Only log actual errors, not initial data loading
      {
         static datetime lastErrorLog = 0;
         if(TimeCurrent() - lastErrorLog > 60)  // Log once per minute max
         {
            Print("Error: Failed to copy MA buffer, code: ", error);
            lastErrorLog = TimeCurrent();
         }
      }
      return 0;
   }

   //--- Set temp buffer as series
   ArraySetAsSeries(TempBuffer, true);

   //--- Calculate starting position
   int start;
   if(prev_calculated == 0)
   {
      //--- First calculation - initialize all values
      start = rates_total - 1;
      //--- Set empty values to EMPTY_VALUE for proper chart display
      for(int i = rates_total - 1; i >= 0; i--)
      {
         MainBuffer[i] = EMPTY_VALUE;
         SignalBuffer[i] = EMPTY_VALUE;
      }

      Print("Indicator initialized, calculating from bar ", start);
   }
   else
   {
      start = prev_calculated - 1;
   }

   //--- Main calculation loop
   int calculated = 0;
   for(int i = start; i >= 0; i--)
   {
      //--- Example: Main line is the MA value
      if(TempBuffer[i] != 0 && TempBuffer[i] != EMPTY_VALUE)
      {
         MainBuffer[i] = TempBuffer[i];

         //--- Example: Signal line is smoothed Main
         if(i < rates_total - InpMAPeriod)
         {
            double sum = 0;
            int validCount = 0;
            for(int j = 0; j < InpMAPeriod; j++)
            {
               if(MainBuffer[i + j] != EMPTY_VALUE)
               {
                  sum += MainBuffer[i + j];
                  validCount++;
               }
            }

            if(validCount > 0)
               SignalBuffer[i] = sum / validCount;
            else
               SignalBuffer[i] = EMPTY_VALUE;
         }
         else
         {
            SignalBuffer[i] = EMPTY_VALUE;
         }

         calculated++;
      }
      else
      {
         MainBuffer[i] = EMPTY_VALUE;
         SignalBuffer[i] = EMPTY_VALUE;
      }
   }

   //--- Return value for next call
   return rates_total;
}

//+------------------------------------------------------------------+
//| Chart event handler                                                |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   //--- Handle chart events if needed
   if(id == CHARTEVENT_CUSTOM + 1)
   {
      //--- Custom event handling
      Print("Custom event received");
   }
}
//+------------------------------------------------------------------+
