---
name: mql5
description: Comprehensive MQL5 development reference and templates for MetaTrader 5 automated trading. Use when developing Expert Advisors (EAs), custom indicators, scripts, services, or any MQL5 program. Triggered by: .mq5/.mqh files, "MQL5", "MetaTrader", "trading robot", "Expert Advisor", "EA", "automated trading", "custom indicator", "trading strategy", "algorithmic trading", or references to MetaTrader 5 platform development.
---

# MQL5 Development

Complete reference for MQL5 (MetaQuotes Language 5) - the high-level language for developing automated trading applications on the MetaTrader 5 platform.

## Quick Start

### Choose Program Type

| Need | Program Type | Key Events |
|------|-------------|------------|
| Automated trading with rule-based execution | Expert Advisor | OnTick, OnTimer, OnTrade |
| Technical analysis visualization | Custom Indicator | OnCalculate |
| One-time action (e.g., close all positions) | Script | OnStart |
| Background monitoring without chart | Service | OnStart |

### Basic Program Structure

```mql5
// Program lifecycle
int OnInit()      // Initialization (returns 0 on success)
void OnDeinit()  // Cleanup

// Event handlers (program-specific)
void OnTick()           // EA: New price quote
void OnStart()          // Script/Service: Program start
int OnCalculate(...)    // Indicator: Recalculation required
```

### Essential Trading Pattern

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

// Open position
trade.Buy(0.1, Symbol());  // 0.1 lots

// Error handling
if(!trade.Buy(lots, symbol)) {
    Print("Buy failed: ", GetLastError());
}
```

## Reference Documentation

Detailed documentation organized by domain:

### Core Trading
- **`references/trading/`** - Order management, trade operations, CTrade class
  - `order_functions.md` - Order operations
  - `position_select.md` - Position management
  - `trade_classes.md` - CTrade and related classes

### Indicators & Analysis
- **`references/indicators/`** - Custom indicators, technical analysis
  - `custom_indicators.md` - Indicator development
  - `timeseries_access.md` - Price data access

### Language Basics
- **`references/basics/`** - Language fundamentals
  - `mql5_language_basics.md` - Syntax, data types, operators
  - `arrays.md` - Array operations
  - `strings.md` - String manipulation

### Advanced Topics
- **`references/advanced/`** - Specialized features
  - `opencl.md` - GPU computing
  - `math.md` - Mathematical functions

### History & Data
- **`references/history/`** - Trade history access
  - `history_deal_get_*.md` - Deal information
  - `history_order_get_*.md` - Order information

## Code Templates

Templates in `assets/templates/`:
- **expert_advisor.mq5** - Full EA with trade management
- **custom_indicator.mq5** - Indicator with buffers
- **script.mq5** - Script template
- **service.mq5** - Service template

## Common Patterns

For position management, trailing stops, signal detection, and best practices, see **`references/patterns.md`**.

## Testing & Debugging

- **Strategy Tester**: Built-in backtesting with visual mode and optimization
- **Print()**: Debug output
- **MetaEditor**: IDE with syntax highlighting, debugger, profiler

## External Resources

- [MQL5 Reference](https://www.mql5.com/en/docs) - Official documentation
- [CodeBase](https://www.mql5.com/en/code) - Free code examples
