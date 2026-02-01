---
name: mql5
description: Comprehensive MQL5 development reference and templates for MetaTrader 5 automated trading. Use when developing Expert Advisors (EAs), custom indicators, scripts, services, or any MQL5 program. Triggered by: .mq5/.mqh files, "MQL5", "MetaTrader", "trading robot", "Expert Advisor", "EA", "automated trading", "custom indicator", "trading strategy", "algorithmic trading", or references to MetaTrader 5 platform development.
---

# MQL5 Development

Complete reference for MQL5 (MetaQuotes Language 5) - the high-level language for developing automated trading applications on the MetaTrader 5 platform.

## Language Overview

MQL5 is a C++-like language designed specifically for financial trading automation. It supports:
- **Expert Advisors (EAs)**: Automated trading robots that execute trades
- **Custom Indicators**: Technical analysis indicators
- **Scripts**: Single-execution actions
- **Services**: Background programs without chart binding
- **Libraries/Includes**: Reusable code modules

## Quick Reference

### Program Structure

```mql5
// Program lifecycle
int OnInit()      // Initialization (returns 0 on success)
void OnDeinit()  // Cleanup

// Event handlers (program-specific)
void OnTick()           // EA: New price quote
void OnStart()          // Script/Service: Program start
int OnCalculate(...)    // Indicator: Recalculation required
void OnTimer()          // Timer event
void OnChartEvent(...)  // Chart events
```

### Trading Classes (Standard Library)

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

// Open a buy position
trade.Buy(0.1, Symbol());  // 0.1 lots

// Set magic number
trade.SetExpertMagicNumber(12345);
```

### Price Data Access

```mql5
double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
double point = SymbolInfoDouble(Symbol(), SYMBOL_POINT);
int digits = (int)SymbolInfoInteger(Symbol(), SYMBOL_DIGITS);
```

## Development Workflow

### 1. Choose Program Type

| Need | Program Type | Key Events |
|------|-------------|------------|
| Automated trading with rule-based execution | Expert Advisor | OnTick, OnTimer, OnTrade |
| Technical analysis visualization | Custom Indicator | OnCalculate |
| One-time action (e.g., close all positions) | Script | OnStart |
| Background monitoring without chart | Service | OnStart |
| Shared code libraries | Library/Include | N/A |

### 2. Access Documentation

Detailed reference documentation is organized in `references/` (see **INDEX.md** for complete list):

**Language Fundamentals:**
- **`language_basics.md`** - Syntax, data types, operators, functions, OOP
- **`basics.md`** - Language fundamentals overview
- **`constants_enums.md`** - Constants, enumerations, and structures
- **`constants_structures.md`** - Predefined constants and data structures

**Trading:**
- **`trading_functions.md`** - Order, position, and history management
- **`trading.md`** - Trading operations overview

**Market Data:**
- **`market_info.md`** - Symbol properties and market information
- **`timeseries_access.md`** - Timeseries and indicator data access

**Indicators:**
- **`technical_indicators.md`** - Built-in technical indicator functions
- **`custom_indicators.md`** - Custom indicator development
- **`indicators.md`** - Custom indicator overview

**Events:**
- **`event_handlers.md`** - Event handler functions (OnInit, OnTick, etc.)
- **`event_handling.md`** - Event handling functions

**Data Structures:**
- **`arrays.md`** - Array operations and dynamic arrays
- **`strings.md`** - String manipulation functions
- **`math.md`** - Mathematical functions and ALGLIB

**Files & I/O:**
- **`file_operations.md`** - File I/O, CSV, binary file handling

**Charts & Objects:**
- **`chart_operations.md`** - Chart manipulation functions
- **`objects.md`** - Graphical objects creation and management

**Other:**
- **`account_info.md`** - Account data and properties
- **`date_time.md`** - Date and time functions
- **`conversion_functions.md`** - Type conversion functions
- **`mql5_programs.md`** - Program types, properties, execution
- **`checkup.md`** - Program verification functions
- **`standard_library.md`** - Built-in classes overview

**Advanced Features:**
- **`matrix_and_vector_methods.md`** - Mathematical operations with matrices and vectors for machine learning
- **`onnx_models.md`** - ONNX machine learning model integration
- **`working_with_opencl.md`** - OpenCL parallel computing on GPU
- **`working_with_databases.md`** - SQLite database operations
- **`working_with_directx.md`** - DirectX 11 3D graphics functions
- **`network_functions.md`** - Network and web requests
- **`python_integration.md`** - Python API integration with MetaTrader 5
- **`economic_calendar.md`** - Economic calendar functions and event data
- **`custom_symbols.md`** - Custom symbol creation and management
- **`trade_signals.md`** - Trade signals management and copying

**See also:** `references/INDEX.md` for the complete list of all 36+ documentation files.

When working on specific features, read the corresponding reference file for detailed API documentation.

### 3. Use Templates

Code templates are available in `assets/templates/`:

```
assets/
├── expert_advisor.mq5     # EA template with trade management
├── custom_indicator.mq5   # Indicator template with buffers
├── script.mq5             # Script template
└── service.mq5            # Service template
```

Copy and customize these templates rather than starting from scratch.

### 4. Key Concepts

#### Indicator Buffers

Custom indicators use indicator buffers for data storage:

```mql5
// Set up indicator buffers in OnInit()
SetIndexBuffer(0, Buffer1, INDICATOR_DATA);
SetIndexBuffer(1, Buffer2, INDICATOR_DATA);
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_LINE);
PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
```

#### Error Handling

Always check return values:

```mql5
if(!trade.Buy(lots, symbol)) {
    Print("Buy failed: ", GetLastError());
    // Handle error
}
```

### 5. Testing and Debugging

**Strategy Tester**: Use MetaTrader 5's built-in tester for backtesting
- Visual mode: See trades execute on chart
- Optimization: Find optimal input parameters
- Forward testing: Validate on out-of-sample data

**Print Debugging**: Use `Print()` for debugging output
```mql5
Print("Current price: ", bid, " Position: ", pos);
```

**MetaEditor**: Built-in IDE with:
- Syntax highlighting and auto-completion
- Debugger with breakpoints
- Profiler for performance analysis

### 6. Common Patterns

#### Position Management

```mql5
// Check if we have an open position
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

#### Trailing Stop

```mql5
void CheckTrailingStop() {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
            double currentSL = PositionGetDouble(POSITION_SL);
            double currentPrice = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY ?
                                SymbolInfoDouble(Symbol(), SYMBOL_BID) :
                                SymbolInfoDouble(Symbol(), SYMBOL_ASK);

            // Implement trailing logic
            if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) {
                double newSL = currentPrice - trailingStop * Point();
                if(newSL > currentSL && newSL > openPrice) {
                    trade.PositionModify(PositionGetInteger(POSITION_TICKET), newSL, PositionGetDouble(POSITION_TP));
                }
            }
        }
    }
}
```

#### Signal Detection

```mql5
bool IsBuySignal() {
    // Example: Moving average crossover
    double maFastCurrent = iMA(Symbol(), Period(), MA_Fast_Period, 0, MODE_SMA, PRICE_CLOSE, 0);
    double maFastPrevious = iMA(Symbol(), Period(), MA_Fast_Period, 0, MODE_SMA, PRICE_CLOSE, 1);
    double maSlowCurrent = iMA(Symbol(), Period(), MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE, 0);
    double maSlowPrevious = iMA(Symbol(), Period(), MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE, 1);

    return (maFastPrevious <= maSlowPrevious && maFastCurrent > maSlowCurrent);
}
```

### 7. Best Practices

- **Always use input parameters** for EA settings
  ```mql5
  input double LotSize = 0.1;
  input int StopLoss = 50;
  input int TakeProfit = 100;
  ```

- **Validate inputs** in OnInit()
  ```mql5
  if(LotSize <= 0) {
    Print("Invalid lot size");
    return INIT_PARAMETERS_INCORRECT;
  }
  ```

- **Use magic numbers** to identify your EA's trades
  ```mql5
  trade.SetExpertMagicNumber(12345);
  ```

- **Check trading permissions**
  ```mql5
  if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) {
      Print("Trading not allowed");
      return INIT_FAILED;
  }
  ```

- **Normalize prices** before trading operations
  ```mql5
  double price = NormalizeDouble(price, digits);
  ```

## Resources

### Code Templates

Ready-to-use templates in `assets/templates/`:
- **expert_advisor.mq5** - Full EA with trade management, signal detection, trailing stop
- **custom_indicator.mq5** - Indicator with multiple buffers and plots
- **script.mq5** - Script template for one-time actions
- **service.mq5** - Service template for background tasks

### Reference Documentation

Comprehensive documentation in `references/` - see full list in section 2. Each file contains detailed API documentation for that topic.

### Scripts

Utility scripts in `scripts/`:
- Helper tools for common MQL5 development tasks
- Code generation utilities
- Validation tools

## When to Use This Skill

This skill activates when you're:
- Working with `.mq5` or `.mqh` files
- Creating Expert Advisors or trading robots
- Developing custom technical indicators
- Writing trading automation scripts
- Asked about MetaTrader 5 platform development
- Need MQL5 function/class reference
- Debugging MQL5 code
- Optimizing trading strategies

## External Resources

- [MQL5 Reference](https://www.mql5.com/en/docs) - Official documentation
- [MQL5 Community](https://www.mql5.com/en/forum) - Community forums
- [CodeBase](https://www.mql5.com/en/code) - Free code examples
- [Articles](https://www.mql5.com/en/articles) - Tutorials and guides
