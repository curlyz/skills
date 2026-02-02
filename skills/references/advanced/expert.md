# Expert Advisor (EA) Development

Expert Advisors (EAs) are automated trading programs that run on MetaTrader 5. They can analyze markets, generate signals, and execute trades automatically based on predefined rules.

## Overview

An Expert Advisor is a program that:
- **Monitors** price ticks and market events
- **Analyzes** market conditions using indicators and algorithms
- **Generates** trading signals (buy/sell)
- **Executes** trades automatically
- **Manages** open positions (stop loss, take profit, trailing)

## EA Structure

### Basic Template

```mql5
//+------------------------------------------------------------------+
//| Expert Advisor initialization function                            |
//+------------------------------------------------------------------+
int OnInit() {
    // One-time initialization
    // - Set up indicators
    // - Validate inputs
    // - Connect to trade classes
    // - Initialize variables

    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert Advisor deinitialization function                          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
    // Cleanup
    // - Release indicators
    // - Close positions if needed
    // - Free memory
    // - Save settings

    Comment("");  // Clear chart comments
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick() {
    // Called on every price tick
    // - Check for new bar
    // - Analyze market
    // - Generate signals
    // - Execute trades
    // - Manage positions
}

//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer() {
    // Called periodically if timer is enabled
    // - Perform periodic checks
    // - Update dashboard
    // - Monitor news
}

//+------------------------------------------------------------------+
//| Trade event handler                                              |
//+------------------------------------------------------------------+
void OnTrade() {
    // Called when trade events occur
    // - Position opened/closed
    // - Order filled
    // - Order modified
}

//+------------------------------------------------------------------+
//| Chart event handler                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam) {
    // Handle chart events
    // - Button clicks
    // - Mouse events
    // - Object creation
}
```

## Event Handlers

### OnInit

Called when EA is attached to chart or parameters are changed.

**Return Values:**
- `INIT_SUCCEEDED` - Successful initialization
- `INIT_FAILED` - Initialization failed, EA will be removed
- `INIT_PARAMETERS_INCORRECT` - Invalid input parameters

**Example:**
```mql5
int OnInit() {
    // Validate inputs
    if(LotSize <= 0 || LotSize > 100) {
        Alert("Invalid lot size: ", LotSize);
        return INIT_PARAMETERS_INCORRECT;
    }

    // Check trading permissions
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) {
        Alert("Trading is disabled in terminal!");
        return INIT_FAILED;
    }

    if(!MQLInfoInteger(MQL_TRADE_ALLOWED)) {
        Alert("Trading is disabled for this EA!");
        return INIT_FAILED;
    }

    // Initialize trade class
    trade.SetExpertMagicNumber(MagicNumber);
    trade.SetDeviationInPoints(Slippage);

    // Set up timer (check every minute)
    EventSetTimer(60);

    Print("EA initialized successfully");
    return INIT_SUCCEEDED;
}
```

### OnDeinit

Called when EA is removed from chart.

**Deinitialization Reasons:**
- `REASON_PROGRAM` - EA removed by user
- `REASON_REMOVE` - EA removed from chart
- `REASON_RECOMPILE` - EA recompiled
- `REASON_CHARTCHANGE` - Symbol or period changed
- `REASON_CHARTCLOSE` - Chart closed
- `REASON_PARAMETERS` - Parameters changed
- `REASON_ACCOUNT` - Account changed

**Example:**
```mql5
void OnDeinit(const int reason) {
    // Kill timer
    EventKillTimer();

    // Clean up chart objects
    ObjectDelete(0, "StatusPanel");

    // Log reason
    string reason_str = "";
    switch(reason) {
        case REASON_REMOVE: reason_str = "EA removed"; break;
        case REASON_RECOMPILE: reason_str = "EA recompiled"; break;
        case REASON_PARAMETERS: reason_str = "Parameters changed"; break;
        case REASON_CHARTCLOSE: reason_str = "Chart closed"; break;
    }

    Print("EA deinitialized: ", reason_str);

    // Optional: Close all positions on removal
    if(reason == REASON_REMOVE && ClosePositionsOnRemove) {
        CloseAllPositions();
    }
}
```

### OnTick

Main EA logic, called on every price tick.

**Best Practices:**
1. Check for new bar to avoid redundant calculations
2. Early return if conditions not met
3. Use error handling
4. Keep logic efficient

**Example:**
```mql5
void OnTick() {
    // Only process on new bar
    if(!IsNewBar()) return;

    // Check if trading is allowed
    if(!IsTradingAllowed()) return;

    // Check for open positions
    if(HasOpenPosition()) {
        ManagePositions();
    } else {
        CheckForEntry();
    }
}

//+------------------------------------------------------------------+
//| Check for new bar                                                |
//+------------------------------------------------------------------+
bool IsNewBar() {
    static datetime lastBarTime = 0;
    datetime currentBarTime = iTime(Symbol(), Period(), 0);

    if(currentBarTime == lastBarTime) {
        return false;
    }

    lastBarTime = currentBarTime;
    return true;
}

//+------------------------------------------------------------------+
//| Check if trading is allowed                                      |
//+------------------------------------------------------------------+
bool IsTradingAllowed() {
    // Check terminal
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) return false;

    // Check EA
    if(!MQLInfoInteger(MQL_TRADE_ALLOWED)) return false;

    // Check connection
    if(!TerminalInfoInteger(TERMINAL_CONNECTED)) return false;

    // Check trading hours
    datetime current = TimeCurrent();
    MqlDateTime timeStruct;
    TimeToStruct(current, timeStruct);

    if(timeStruct.hour < StartHour || timeStruct.hour >= EndHour) {
        return false;
    }

    return true;
}
```

### OnTrade

Called when trade events occur.

**Trade Events:**
- Position opened
- Position closed
- Order filled
- Order modified
- Stop loss/take profit triggered

**Example:**
```mql5
void OnTrade() {
    // Check for new positions
    static int lastPositionsTotal = 0;

    int currentPositions = PositionsTotal();

    if(currentPositions > lastPositionsTotal) {
        Print("New position opened");

        // Get last opened position
        if(PositionSelectByTicket(PositionGetTicket(currentPositions - 1))) {
            ulong ticket = PositionGetInteger(POSITION_TICKET);
            string symbol = PositionGetString(POSITION_SYMBOL);
            double volume = PositionGetDouble(POSITION_VOLUME);
            double price = PositionGetDouble(POSITION_PRICE_OPEN);

            Print("Position opened: Ticket=", ticket,
                  " Symbol=", symbol,
                  " Volume=", volume,
                  " Price=", price);
        }
    }
    else if(currentPositions < lastPositionsTotal) {
        Print("Position closed");
    }

    lastPositionsTotal = currentPositions;
}
```

### OnTimer

Called periodically if timer is enabled with `EventSetTimer()`.

**Example:**
```mql5
int OnInit() {
    // Set timer to check every 60 seconds
    EventSetTimer(60);
    return INIT_SUCCEEDED;
}

void OnTimer() {
    // Perform periodic tasks
    UpdateStatusPanel();
    CheckNewsEvents();
    UpdateStatistics();
}

void OnDeinit(const int reason) {
    // Don't forget to kill timer
    EventKillTimer();
}
```

### OnChartEvent

Handle chart events like button clicks, mouse movements.

**Example:**
```mql5
int OnInit() {
    // Enable chart events
    // Create button
    ObjectCreate(0, "BuyButton", OBJ_BUTTON, 0, 0, 0);
    ObjectSetInteger(0, "BuyButton", OBJPROP_CORNER, CORNER_RIGHT_UPPER);
    ObjectSetInteger(0, "BuyButton", OBJPROP_XDISTANCE, 100);
    ObjectSetInteger(0, "BuyButton", OBJPROP_YDISTANCE, 20);
    ObjectSetInteger(0, "BuyButton", OBJPROP_XSIZE, 80);
    ObjectSetInteger(0, "BuyButton", OBJPROP_YSIZE, 30);
    ObjectSetString(0, "BuyButton", OBJPROP_TEXT, "BUY");
    ObjectSetInteger(0, "BuyButton", OBJPROP_STATE, false);

    return INIT_SUCCEEDED;
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam) {
    // Button click
    if(id == CHARTEVENT_OBJECT_CLICKED) {
        if(sparam == "BuyButton") {
            // Reset button state
            ObjectSetInteger(0, "BuyButton", OBJPROP_STATE, false);

            // Execute buy
            ExecuteBuy();
        }
    }
}
```

## Trading Classes

### CTrade Class

Standard library class for trading operations.

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

int OnInit() {
    // Configure trade object
    trade.SetExpertMagicNumber(12345);  // Unique ID
    trade.SetDeviationInPoints(10);     // Max slippage
    trade.SetTypeFilling(ORDER_FILLING_IOC);  // Filling mode
    trade.SetAsyncMode(false);          // Synchronous mode

    return INIT_SUCCEEDED;
}

void OnTick() {
    // Buy example
    if(BuySignal) {
        double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
        if(!trade.Buy(LotSize, Symbol(), ask, 0, 0, "EA Buy")) {
            Print("Buy failed: ", GetLastError());
        }
    }

    // Sell example
    if(SellSignal) {
        double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
        if(!trade.Sell(LotSize, Symbol(), bid, 0, 0, "EA Sell")) {
            Print("Sell failed: ", GetLastError());
        }
    }
}
```

### Position Management

```mql5
//+------------------------------------------------------------------+
//| Close all positions for this EA                                 |
//+------------------------------------------------------------------+
void CloseAllPositions() {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            // Check if position belongs to this EA
            if(PositionGetInteger(POSITION_MAGIC) == MagicNumber &&
               PositionGetString(POSITION_SYMBOL) == Symbol()) {

                ulong ticket = PositionGetInteger(POSITION_TICKET);
                if(!trade.PositionClose(ticket)) {
                    Print("Failed to close position ", ticket);
                }
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Modify stop loss and take profit                                |
//+------------------------------------------------------------------+
void ModifyPosition(ulong ticket, double sl, double tp) {
    if(!trade.PositionModify(ticket, sl, tp)) {
        Print("Failed to modify position ", ticket);
    }
}
```

## Signal Detection

### Example: Moving Average Crossover

```mql5
//+------------------------------------------------------------------+
//| Check for buy signal                                            |
//+------------------------------------------------------------------+
bool IsBuySignal() {
    // Get indicator values
    int maFastHandle = iMA(Symbol(), Period(), MAPeriodFast, 0, MODE_SMA, PRICE_CLOSE);
    int maSlowHandle = iMA(Symbol(), Period(), MAPeriodSlow, 0, MODE_SMA, PRICE_CLOSE);

    double maFastCurrent, maFastPrevious;
    double maSlowCurrent, maSlowPrevious;

    // Copy current and previous values
    if(CopyBuffer(maFastHandle, 0, 0, 2, maFastBuffer) < 2) return false;
    if(CopyBuffer(maSlowHandle, 0, 0, 2, maSlowBuffer) < 2) return false;

    maFastCurrent = maFastBuffer[0];
    maFastPrevious = maFastBuffer[1];
    maSlowCurrent = maSlowBuffer[0];
    maSlowPrevious = maSlowBuffer[1];

    // Check for crossover
    return (maFastPrevious <= maSlowPrevious && maFastCurrent > maSlowCurrent);
}
```

### Example: RSI Oversold/Overbought

```mql5
bool IsBuySignal() {
    int rsiHandle = iRSI(Symbol(), Period(), RSIPeriod, PRICE_CLOSE);

    double rsiBuffer[];
    if(CopyBuffer(rsiHandle, 0, 0, 1, rsiBuffer) < 1) return false;

    return (rsiBuffer[0] < RSI_Oversold);
}

bool IsSellSignal() {
    int rsiHandle = iRSI(Symbol(), Period(), RSIPeriod, PRICE_CLOSE);

    double rsiBuffer[];
    if(CopyBuffer(rsiHandle, 0, 0, 1, rsiBuffer) < 1) return false;

    return (rsiBuffer[0] > RSI_Overbought);
}
```

## Position Management

### Trailing Stop

```mql5
void CheckTrailingStop() {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            // Check if position belongs to this EA
            if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
               PositionGetString(POSITION_SYMBOL) != Symbol()) {
                continue;
            }

            ulong ticket = PositionGetInteger(POSITION_TICKET);
            double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
            double currentSL = PositionGetDouble(POSITION_SL);
            double currentTP = PositionGetDouble(POSITION_TP);
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

            double newSL = currentSL;

            if(type == POSITION_TYPE_BUY) {
                double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
                double trail = TrailingStop * Point();

                if(bid - openPrice > trail) {
                    newSL = bid - trail;
                    if(newSL > currentSL) {
                        trade.PositionModify(ticket, newSL, currentTP);
                    }
                }
            }
            else if(type == POSITION_TYPE_SELL) {
                double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
                double trail = TrailingStop * Point();

                if(openPrice - ask > trail) {
                    newSL = ask + trail;
                    if(newSL < currentSL || currentSL == 0) {
                        trade.PositionModify(ticket, newSL, currentTP);
                    }
                }
            }
        }
    }
}
```

### Breakeven

```mql5
void MoveToBreakeven() {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetInteger(POSITION_MAGIC) != MagicNumber) continue;

            ulong ticket = PositionGetInteger(POSITION_TICKET);
            double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
            double currentSL = PositionGetDouble(POSITION_SL);
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

            double breakevenPoints = BreakevenPoints * Point();

            if(type == POSITION_TYPE_BUY) {
                double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
                if(bid - openPrice >= breakevenPoints && currentSL < openPrice) {
                    trade.PositionModify(ticket, openPrice + 1 * Point(), PositionGetDouble(POSITION_TP));
                }
            }
            else if(type == POSITION_TYPE_SELL) {
                double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
                if(openPrice - ask >= breakevenPoints && (currentSL > openPrice || currentSL == 0)) {
                    trade.PositionModify(ticket, openPrice - 1 * Point(), PositionGetDouble(POSITION_TP));
                }
            }
        }
    }
}
```

## Risk Management

### Position Sizing

```mql5
double CalculateLotSize(double riskPercent, double stopLossPoints) {
    double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    double riskAmount = accountBalance * riskPercent / 100.0;
    double tickValue = SymbolInfoDouble(Symbol(), SYMBOL_TRADE_TICK_VALUE);
    double tickSize = SymbolInfoDouble(Symbol(), SYMBOL_TRADE_TICK_SIZE);
    double pointValue = tickValue / tickSize * Point();

    double lotSize = riskAmount / (stopLossPoints * pointValue);

    // Normalize
    double minLot = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MAX);
    double lotStep = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_STEP);

    lotSize = MathFloor(lotSize / lotStep) * lotStep;
    lotSize = MathMax(lotSize, minLot);
    lotSize = MathMin(lotSize, maxLot);

    return lotSize;
}
```

### Max Drawdown Protection

```mql5
bool CheckDrawdown() {
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);

    double drawdownPercent = (balance - equity) / balance * 100.0;

    if(drawdownPercent > MaxDrawdownPercent) {
        Print("Max drawdown exceeded: ", drawdownPercent, "%");
        CloseAllPositions();
        return false;
    }

    return true;
}
```

## Complete EA Example

```mql5
//+------------------------------------------------------------------+
//| Simple Moving Average Crossover EA                               |
//+------------------------------------------------------------------+
#property strict
#property version "1.00"

#include <Trade/Trade.mqh>

// Input parameters
input int FastMAPeriod = 10;
input int SlowMAPeriod = 20;
input double LotSize = 0.1;
input int StopLossPoints = 500;
input int TakeProfitPoints = 1000;
input int MagicNumber = 12345;
input bool UseTrailingStop = true;
input int TrailingStopPoints = 300;

// Global variables
CTrade trade;
int fastMAHandle;
int slowMAHandle;

//+------------------------------------------------------------------+
//| Expert initialization function                                    |
//+------------------------------------------------------------------+
int OnInit() {
    // Validate inputs
    if(LotSize <= 0) {
        Alert("Invalid lot size");
        return INIT_PARAMETERS_INCORRECT;
    }

    // Initialize trade
    trade.SetExpertMagicNumber(MagicNumber);
    trade.SetDeviationInPoints(10);

    // Create indicators
    fastMAHandle = iMA(Symbol(), Period(), FastMAPeriod, 0, MODE_SMA, PRICE_CLOSE);
    slowMAHandle = iMA(Symbol(), Period(), SlowMAPeriod, 0, MODE_SMA, PRICE_CLOSE);

    if(fastMAHandle == INVALID_HANDLE || slowMAHandle == INVALID_HANDLE) {
        Alert("Failed to create indicators");
        return INIT_FAILED;
    }

    Print("MA Crossover EA initialized");
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
    // Release indicators
    IndicatorRelease(fastMAHandle);
    IndicatorRelease(slowMAHandle);

    Comment("");
    Print("EA deinitialized");
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick() {
    // Only process on new bar
    static datetime lastBarTime = 0;
    datetime currentBarTime = iTime(Symbol(), Period(), 0);

    if(currentBarTime == lastBarTime) return;
    lastBarTime = currentBarTime;

    // Manage existing positions
    ManagePositions();

    // Check for new signals
    if(!HasOpenPosition()) {
        CheckForEntry();
    }
}

//+------------------------------------------------------------------+
//| Check for entry signals                                         |
//+------------------------------------------------------------------+
void CheckForEntry() {
    // Get MA values
    double fastMA[2], slowMA[2];

    if(CopyBuffer(fastMAHandle, 0, 0, 2, fastMA) < 2) return;
    if(CopyBuffer(slowMAHandle, 0, 0, 2, slowMA) < 2) return;

    // Check for crossover
    bool buySignal = (fastMA[1] <= slowMA[1] && fastMA[0] > slowMA[0]);
    bool sellSignal = (fastMA[1] >= slowMA[1] && fastMA[0] < slowMA[0]);

    double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
    double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);

    if(buySignal) {
        double sl = ask - StopLossPoints * Point();
        double tp = ask + TakeProfitPoints * Point();

        if(trade.Buy(LotSize, Symbol(), ask, sl, tp, "MA Crossover Buy")) {
            Print("Buy order executed");
        }
    }
    else if(sellSignal) {
        double sl = bid + StopLossPoints * Point();
        double tp = bid - TakeProfitPoints * Point();

        if(trade.Sell(LotSize, Symbol(), bid, sl, tp, "MA Crossover Sell")) {
            Print("Sell order executed");
        }
    }
}

//+------------------------------------------------------------------+
//| Manage existing positions                                        |
//+------------------------------------------------------------------+
void ManagePositions() {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
               PositionGetString(POSITION_SYMBOL) != Symbol()) {
                continue;
            }

            ulong ticket = PositionGetInteger(POSITION_TICKET);

            // Trailing stop
            if(UseTrailingStop) {
                ApplyTrailingStop(ticket);
            }

            // Check exit signal
            if(CheckExitSignal()) {
                if(trade.PositionClose(ticket)) {
                    Print("Position closed: ", ticket);
                }
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Apply trailing stop                                              |
//+------------------------------------------------------------------+
void ApplyTrailingStop(ulong ticket) {
    if(!PositionSelectByTicket(ticket)) return;

    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);
    ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

    double newSL = currentSL;
    double trail = TrailingStopPoints * Point();

    if(type == POSITION_TYPE_BUY) {
        double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
        if(bid - openPrice > trail) {
            newSL = bid - trail;
            if(newSL > currentSL) {
                trade.PositionModify(ticket, newSL, currentTP);
            }
        }
    }
    else if(type == POSITION_TYPE_SELL) {
        double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
        if(openPrice - ask > trail) {
            newSL = ask + trail;
            if(newSL < currentSL || currentSL == 0) {
                trade.PositionModify(ticket, newSL, currentTP);
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Check for exit signals                                          |
//+------------------------------------------------------------------+
bool CheckExitSignal() {
    double fastMA[1], slowMA[1];

    if(CopyBuffer(fastMAHandle, 0, 0, 1, fastMA) < 1) return false;
    if(CopyBuffer(slowMAHandle, 0, 0, 1, slowMA) < 1) return false;

    if(!PositionSelectByTicket(PositionGetTicket(0))) return false;

    ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

    // Exit when MAs cross back
    if(type == POSITION_TYPE_BUY) {
        return (fastMA[0] < slowMA[0]);
    }
    else if(type == POSITION_TYPE_SELL) {
        return (fastMA[0] > slowMA[0]);
    }

    return false;
}

//+------------------------------------------------------------------+
//| Check if EA has open position                                   |
//+------------------------------------------------------------------+
bool HasOpenPosition() {
    for(int i = 0; i < PositionsTotal(); i++) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetInteger(POSITION_MAGIC) == MagicNumber &&
               PositionGetString(POSITION_SYMBOL) == Symbol()) {
                return true;
            }
        }
    }
    return false;
}
```

## Best Practices

1. **Always validate inputs** in `OnInit()`
2. **Use magic numbers** to identify EA trades
3. **Check return values** for all trade operations
4. **Handle errors gracefully**
5. **Use proper risk management** (position sizing, stop loss)
6. **Test thoroughly** in Strategy Tester
7. **Use comments** for debugging
8. **Keep OnTick() efficient**
9. **Release resources** in `OnDeinit()`
10. **Document your code**

## See Also

- [Trading Functions](trading_functions.md) - Trade operations
- [Indicators](indicators.md) - Technical indicators
- [Account Information](account_information.md) - Account data
- [Order Functions](order_functions.md) - Order management
