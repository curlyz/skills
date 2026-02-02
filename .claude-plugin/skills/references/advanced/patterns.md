# Common MQL5 Patterns

Essential patterns for Expert Advisors and trading applications.

## Position Management

### Check for Open Position

```mql5
bool HasOpenPosition(string symbol, ENUM_POSITION_TYPE type) {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetString(POSITION_SYMBOL) == symbol &&
               PositionGetInteger(POSITION_TYPE) == type) {
                return true;
            }
        }
    }
    return false;
}
```

### Count Positions by Symbol

```mql5
int CountPositions(string symbol) {
    int count = 0;
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetString(POSITION_SYMBOL) == symbol) {
                count++;
            }
        }
    }
    return count;
}
```

## Trailing Stop

```mql5
input double TrailingStop = 50;  // Points

void CheckTrailingStop() {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
            double currentSL = PositionGetDouble(POSITION_SL);
            ulong ticket = PositionGetInteger(POSITION_TICKET);

            double currentPrice = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ?
                                SymbolInfoDouble(Symbol(), SYMBOL_BID) :
                                SymbolInfoDouble(Symbol(), SYMBOL_ASK);

            if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) {
                double newSL = currentPrice - TrailingStop * Point();
                if(newSL > currentSL && newSL > openPrice) {
                    trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
                }
            } else {
                double newSL = currentPrice + TrailingStop * Point();
                if(newSL < currentSL && newSL < openPrice) {
                    trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
                }
            }
        }
    }
}
```

## Signal Detection

### Moving Average Crossover

```mql5
input int MA_Fast_Period = 10;
input int MA_Slow_Period = 20;

bool IsBuySignal() {
    double maFastCurrent = iMA(Symbol(), Period(), MA_Fast_Period, 0, MODE_SMA, PRICE_CLOSE, 0);
    double maFastPrevious = iMA(Symbol(), Period(), MA_Fast_Period, 0, MODE_SMA, PRICE_CLOSE, 1);
    double maSlowCurrent = iMA(Symbol(), Period(), MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE, 0);
    double maSlowPrevious = iMA(Symbol(), Period(), MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE, 1);

    return (maFastPrevious <= maSlowPrevious && maFastCurrent > maSlowCurrent);
}

bool IsSellSignal() {
    double maFastCurrent = iMA(Symbol(), Period(), MA_Fast_Period, 0, MODE_SMA, PRICE_CLOSE, 0);
    double maFastPrevious = iMA(Symbol(), Period(), MA_Fast_Period, 0, MODE_SMA, PRICE_CLOSE, 1);
    double maSlowCurrent = iMA(Symbol(), Period(), MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE, 0);
    double maSlowPrevious = iMA(Symbol(), Period(), MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE, 1);

    return (maFastPrevious >= maSlowPrevious && maFastCurrent < maSlowCurrent);
}
```

### Breakout Detection

```mql5
input int BreakoutPeriod = 20;
input double BreakoutMultiplier = 1.5;

bool IsBreakoutSignal() {
    double high[]; CopyHigh(Symbol(), Period(), 1, BreakoutPeriod, high);
    double low[];  CopyLow(Symbol(), Period(), 1, BreakoutPeriod, low);
    double close[]; CopyClose(Symbol(), Period(), 0, 1, close);

    double highestHigh = high[ArrayMaximum(high)];
    double lowestLow = low[ArrayMinimum(low)];
    double range = highestHigh - lowestLow;

    return (close[0] > highestLow + BreakoutMultiplier * range);
}
```

## Best Practices

### Input Parameters

Always use input parameters for EA settings:

```mql5
input double LotSize = 0.1;       // Lot size
input int StopLoss = 50;           // Stop loss in points
input int TakeProfit = 100;        // Take profit in points
input int MagicNumber = 12345;     // Expert advisor ID
input int MaxPositions = 1;        // Maximum open positions
```

### Input Validation

Validate inputs in OnInit():

```mql5
int OnInit() {
    if(LotSize <= 0) {
        Print("Invalid lot size");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(StopLoss < 0 || TakeProfit < 0) {
        Print("Invalid SL/TP values");
        return INIT_PARAMETERS_INCORRECT;
    }

    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) {
        Print("Trading not allowed");
        return INIT_FAILED;
    }

    trade.SetExpertMagicNumber(MagicNumber);
    return INIT_SUCCEEDED;
}
```

### Magic Numbers

Set magic number to identify EA trades:

```mql5
CTrade trade;

int OnInit() {
    trade.SetExpertMagicNumber(MagicNumber);
    return INIT_SUCCEEDED;
}

// Filter positions by magic number
bool IsMyPosition(ulong ticket) {
    if(PositionSelectByTicket(ticket)) {
        return PositionGetInteger(POSITION_MAGIC) == MagicNumber;
    }
    return false;
}
```

### Price Normalization

Always normalize prices before trading:

```mql5
int digits = (int)SymbolInfoInteger(Symbol(), SYMBOL_DIGITS);

double NormalizePrice(double price) {
    return NormalizeDouble(price, digits);
}

// Usage
double ask = NormalizePrice(SymbolInfoDouble(Symbol(), SYMBOL_ASK));
double sl = NormalizePrice(ask - StopLoss * Point());
double tp = NormalizePrice(ask + TakeProfit * Point());
```

### Risk Management

Calculate lot size based on risk:

```mql5
input double RiskPercent = 1.0;  // Risk per trade in %

double CalculateLotSize(double stopLossPoints) {
    double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    double riskAmount = accountBalance * RiskPercent / 100;
    double tickValue = SymbolInfoDouble(Symbol(), SYMBOL_TRADE_TICK_VALUE);
    double tickSize = SymbolInfoDouble(Symbol(), SYMBOL_TRADE_TICK_SIZE);

    double lotStep = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_STEP);
    double minLot = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MAX);

    double lotSize = riskAmount / (stopLossPoints * tickValue / tickSize);

    // Normalize to lot step
    lotSize = MathFloor(lotSize / lotStep) * lotStep;
    lotSize = MathMax(lotSize, minLot);
    lotSize = MathMin(lotSize, maxLot);

    return NormalizeDouble(lotSize, 2);
}
```

### Error Handling

Handle trade errors properly:

```mql5
void OpenBuyPosition(double lots, double sl, double tp) {
    if(!trade.Buy(lots, Symbol(), 0, sl, tp)) {
        int error = GetLastError();
        Print("Buy failed: ", error, " - ", ErrorDescription(error));

        switch(error) {
            case TRADE_RETCODE_REQUOTE:
            case TRADE_RETCODE_REJECT:
                // Retry after delay
                Sleep(1000);
                break;
            case TRADE_RETCODE_NO_MONEY:
                Print("Insufficient funds");
                break;
            case TRADE_RETCODE_POSITION_CLOSED:
                Print("Position already closed");
                break;
        }
    }
}
```

### Time-Based Trading

Restrict trading to specific hours:

```mql5
input int StartHour = 8;   // Trading start hour
input int EndHour = 20;    // Trading end hour

bool IsTradingTime() {
    MqlDateTime timeStruct;
    TimeToStruct(TimeCurrent(), timeStruct);
    int currentHour = timeStruct.hour;

    if(StartHour < EndHour) {
        return (currentHour >= StartHour && currentHour < EndHour);
    } else {
        // Overnight session
        return (currentHour >= StartHour || currentHour < EndHour);
    }
}

void OnTick() {
    if(!IsTradingTime()) return;

    // Trading logic here
}
```

## Indicator Buffers

Custom indicators use indicator buffers for data storage:

```mql5
double Buffer1[];
double Buffer2[];

int OnInit() {
    SetIndexBuffer(0, Buffer1, INDICATOR_DATA);
    SetIndexBuffer(1, Buffer2, INDICATOR_DATA);

    PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_LINE);
    PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);

    return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[]) {
    if(rates_total < MA_Period) return 0;

    int start = (prev_calculated == 0) ? MA_Period - 1 : prev_calculated - 1;

    for(int i = start; i < rates_total; i++) {
        // Indicator calculation here
        Buffer1[i] = close[i];
        Buffer2[i] = 0;
    }

    return rates_total;
}
```
