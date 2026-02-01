---
title: Predefined Variables
source: https://www.mql5.com/en/docs/predefined
fetched: 2026-02-01
category: Language
priority: CRITICAL
---

# Predefined Variables

**Source:** [https://www.mql5.com/en/docs/predefined](https://www.mql5.com/en/docs/predefined)

**Fetched:** 2026-02-01

---

## Table of Contents

- [Overview](#overview)
- [Why Use Predefined Variables](#why-use-predefined-variables)
- [Market Environment Variables](#market-environment-variables)
  - [_Symbol](#_symbol)
  - [_Period](#_period)
  - [_Point](#_point)
  - [_Digits](#_digits)
- [Error Handling Variables](#error-handling-variables)
  - [_LastError](#_lasterror)
- [Program State Variables](#program-state-variables)
  - [_StopFlag](#_stopflag)
  - [_UninitReason](#_uninitreason)
- [Indicator Variables](#indicator-variables)
  - [_AppliedTo](#_appliedto)
- [System Variables](#system-variables)
  - [_RandomSeed](#_randomseed)
  - [_IsX64](#_isx64)
- [Comparison with Function Calls](#comparison-with-function-calls)
- [Best Practices](#best-practices)
- [Performance Considerations](#performance-considerations)
- [Common Pitfalls](#common-pitfalls)
- [See Also](#see-also)

---

## Overview

For each executable MQL5 program (Expert Advisor, script, or custom indicator), a set of **predefined variables** is supported. These variables reflect the state of the current price chart and the terminal environment at the moment the program is started.

### Key Characteristics

**Predefined variables are:**
- **Read-only** (except `_LastError`, which can be reset via `ResetLastError()`)
- **Set by the client terminal** before program execution
- **Available globally** within the MQL5 program
- **Constant** during program execution (values don't change)
- **NOT available in libraries** (libraries use variables from the calling program)

**IMPORTANT:** Predefined variables cannot be defined in a library. A library uses such variables that are defined in the program from which this library is called.

---

## Why Use Predefined Variables

### Advantages

1. **Performance**: Direct memory access, no function call overhead
2. **Convenience**: Always available without function calls
3. **Reliability**: Set by the terminal, guaranteed to be valid
4. **Efficiency**: Faster than equivalent function calls

### When to Use

- Accessing current symbol, period, or point values
- Error handling in tight loops
- Performance-critical code sections
- Simple, frequently accessed data

---

## Market Environment Variables

### _Symbol

**Description:** The symbol name of the current chart (e.g., "EURUSD", "GBPUSD")

**Data Type:** `string`

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Used in indicators and Expert Advisors
- Returns the symbol of the chart where the program is running
- Essential for multi-timeframe and multi-symbol analysis

**Code Example:**

```mql5
// Get current symbol name
string currentSymbol = _Symbol;  // e.g., "EURUSD"

// Print symbol information
Print("Running on symbol: ", _Symbol);

// Use in indicator calculation
int maHandle = iMA(_Symbol, _Period, 14, 0, MODE_SMA, PRICE_CLOSE);

// Multi-symbol EA example
input string SecondarySymbol = "GBPUSD";

void OnTick() {
    // Current chart symbol
    string primary = _Symbol;  // e.g., "EURUSD"

    // Compare symbols
    if(_Symbol == "EURUSD") {
        // EURUSD-specific logic
    }

    // Create indicators for different symbols
    int handle1 = iMA(_Symbol, PERIOD_CURRENT, 14, 0, MODE_SMA, PRICE_CLOSE);
    int handle2 = iMA(SecondarySymbol, PERIOD_CURRENT, 14, 0, MODE_SMA, PRICE_CLOSE);
}
```

**Common Use Cases:**
- Symbol-specific trading logic
- Multi-symbol portfolio analysis
- Dynamic indicator creation
- Symbol filtering and conditions

**Equivalent Function:**
```mql5
// Function equivalent (slower)
string symbol = Symbol();  // Same value as _Symbol
```

---

### _Period

**Description:** The timeframe (chart period) of the current chart in minutes

**Data Type:** `ENUM_TIMEFRAMES` (int)

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Used in all program types
- Returns the timeframe of the chart where the program runs
- Essential for multi-timeframe analysis

**Timeframe Values:**

| Constant | Value | Description |
|----------|-------|-------------|
| `PERIOD_M1` | 1 | 1 minute |
| `PERIOD_M5` | 5 | 5 minutes |
| `PERIOD_M15` | 15 | 15 minutes |
| `PERIOD_M30` | 30 | 30 minutes |
| `PERIOD_H1` | 60 | 1 hour |
| `PERIOD_H4` | 240 | 4 hours |
| `PERIOD_D1` | 1440 | Daily |
| `PERIOD_W1` | 10080 | Weekly |
| `PERIOD_MN1` | 43200 | Monthly |

**Code Example:**

```mql5
// Get current timeframe
ENUM_TIMEFRAMES currentPeriod = _Period;  // e.g., PERIOD_H1

// Print timeframe
Print("Current timeframe: ", _Period, " minutes");

// Timeframe-specific logic
void OnTick() {
    if(_Period == PERIOD_M1) {
        // Scalping strategy for 1-minute chart
    }
    else if(_Period == PERIOD_H4) {
        // Swing trading strategy for 4-hour chart
    }
    else if(_Period >= PERIOD_D1) {
        // Long-term strategy for daily/weekly/monthly
    }
}

// Multi-timeframe indicator
int maHandle1 = iMA(_Symbol, _Period, 14, 0, MODE_SMA, PRICE_CLOSE);           // Current TF
int maHandle2 = iMA(_Symbol, PERIOD_H1, 50, 0, MODE_SMA, PRICE_CLOSE);           // 1-hour TF
int maHandle3 = iMA(_Symbol, PERIOD_D1, 200, 0, MODE_SMA, PRICE_CLOSE);          // Daily TF

// Convert timeframe to string
string GetTimeframeName(ENUM_TIMEFRAMES period) {
    switch(period) {
        case PERIOD_M1:  return "M1";
        case PERIOD_M5:  return "M5";
        case PERIOD_M15: return "M15";
        case PERIOD_M30: return "M30";
        case PERIOD_H1:  return "H1";
        case PERIOD_H4:  return "H4";
        case PERIOD_D1:  return "D1";
        case PERIOD_W1:  return "W1";
        case PERIOD_MN1: return "MN";
        default:         return "Unknown";
    }
}

Print("Timeframe: ", GetTimeframeName(_Period));
```

**Common Use Cases:**
- Timeframe-specific trading strategies
- Multi-timeframe analysis
- Dynamic indicator parameters based on timeframe
- Adaptive risk management based on timeframe

**Equivalent Function:**
```mql5
// Function equivalent (slower)
ENUM_TIMEFRAMES period = Period();  // Same value as _Period
```

---

### _Point

**Description:** The point value of the current symbol in the quote currency

**Data Type:** `double`

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Used for price normalization and calculations
- Represents the smallest price change possible
- Essential for setting stop loss, take profit, and trailing stops

**Understanding Point vs Pip:**
- **Point**: Smallest price change (e.g., 0.00001 for EURUSD)
- **Pip**: Usually 10 points (0.0001 for EURUSD, 0.01 for USDJPY)

**Code Example:**

```mql5
// Get point value
double point = _Point;  // e.g., 0.00001 for EURUSD

// Print point value
Print("Point value for ", _Symbol, ": ", _Point);

// Calculate stop loss using points
double entryPrice = 1.10000;
double stopLossPoints = 500;  // 500 points
double stopLoss = entryPrice - (stopLossPoints * _Point);

// Normalize price to point precision
double NormalizeToPoint(double price) {
    return NormalizeDouble(price, (int)MathCeil(MathAbs(MathLog10(_Point))));
}

// Trailing stop example
void UpdateTrailingStop() {
    double stopLossPoints = 300;
    double newStopLoss = Bid - (stopLossPoints * _Point);

    // Ensure stop loss is at minimum distance from current price
    double stopLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
    if(Bid - newStopLoss < stopLevel) {
        newStopLoss = Bid - stopLevel;
    }

    // Modify position...
}

// Calculate profit/loss in points
double CalculateProfitInPoints(double openPrice, double closePrice) {
    return (closePrice - openPrice) / _Point;
}

// Example: 50 pip movement
void OnTick() {
    double pipSize = _Point * 10;  // 1 pip = 10 points for most pairs
    double targetPips = 50;
    double targetPoints = targetPips * 10;

    double targetPrice = Ask + (targetPoints * _Point);
}
```

**Common Use Cases:**
- Setting stop loss and take profit levels
- Calculating price distances
- Normalizing prices
- Trailing stop implementations
- Profit/loss calculations

**Equivalent Function:**
```mql5
// Function equivalent (slower)
double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);  // Same value as _Point
```

---

### _Digits

**Description:** The number of digits after the decimal point for the current symbol prices

**Data Type:** `int`

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Used for price normalization and display formatting
- Indicates price precision
- Essential for proper price comparisons and storage

**Typical Values:**
- **Forex pairs:** 2 or 3 digits (e.g., USDJPY: 109.500)
- **Forex majors:** 5 digits (e.g., EURUSD: 1.10000)
- **Indices:** 1 or 2 digits (e.g., S&P 500: 4500.50)
- **Metals:** 2 digits (e.g., Gold: 1800.50)

**Code Example:**

```mql5
// Get digits
int digits = _Digits;  // e.g., 5 for EURUSD, 2 for USDJPY

// Print digits
Print("Digits for ", _Symbol, ": ", _Digits);

// Normalize price using _Digits
double NormalizePrice(double price) {
    return NormalizeDouble(price, _Digits);
}

// Format price for display
string FormatPrice(double price) {
    return DoubleToString(price, _Digits);
}

// Buy order example
void PlaceBuyOrder() {
    double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    double stopLoss = ask - (500 * _Point);  // 500 points

    // Normalize both to symbol's precision
    ask = NormalizeDouble(ask, _Digits);
    stopLoss = NormalizeDouble(stopLoss, _Digits);

    MqlTradeRequest request = {};
    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = 0.1;
    request.type = ORDER_TYPE_BUY;
    request.price = ask;
    request.sl = stopLoss;

    // Send order...
}

// Compare prices safely
bool IsPriceEqual(double price1, double price2, double tolerancePoints = 1) {
    double tolerance = tolerancePoints * _Point;
    return MathAbs(price1 - price2) <= tolerance;
}

// Adaptive precision display
void DisplayPriceInfo() {
    double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);

    Print("Bid: ", DoubleToString(bid, _Digits));
    Print("Spread: ", spread, " points");
}

// Volume normalization (some symbols have different volume precision)
input int VolumePrecision = 2;

double NormalizeVolume(double volume) {
    return NormalizeDouble(volume, VolumePrecision);
}
```

**Common Use Cases:**
- Price normalization
- Display formatting
- Price comparison with tolerance
- Order price validation
- Logging and debugging

**Equivalent Function:**
```mql5
// Function equivalent (slower)
int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);  // Same value as _Digits
```

---

## Error Handling Variables

### _LastError

**Description:** The error code from the last operation during program execution

**Data Type:** `int`

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Critical for error handling and debugging
- Can be reset to zero using `ResetLastError()`
- Should be checked after critical operations

**Key Property:** This is the **ONLY predefined variable that can be modified** (via `ResetLastError()`)

**Error Code Range:**
- `0` - No error
- `4001-4030` - Runtime errors (see error codes documentation)
- `4001-4900` - Critical errors

**Code Example:**

```mql5
// Basic error checking
void OnTick() {
    ResetLastError();  // Clear previous error

    int handle = iMA(_Symbol, _Period, 14, 0, MODE_SMA, PRICE_CLOSE);

    if(handle == INVALID_HANDLE) {
        int error = _LastError;  // Get last error code
        Print("Error creating indicator: ", error, " - ", ErrorDescription(error));
        return;
    }

    // Continue...
}

// Comprehensive error handling function
bool SafeOpenPosition(double lots, double sl, double tp) {
    ResetLastError();

    MqlTradeRequest request = {};
    MqlTradeResult result = {};

    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = lots;
    request.type = ORDER_TYPE_BUY;
    request.price = Ask;
    request.sl = sl;
    request.tp = tp;
    request.comment = "Safe position";

    if(!OrderSend(request, result)) {
        int error = _LastError;
        Print("Order failed: ", error, " - ", ErrorDescription(error));
        Print("Return code: ", result.retcode);
        return false;
    }

    return true;
}

// Function to get error description
string ErrorDescription(int errorCode) {
    switch(errorCode) {
        case 0:     return "No error";
        case 1:     return "No error, but result unknown";
        case 2:     return "Common error";
        case 3:     return "Invalid parameters";
        case 4:     return "Trade server busy";
        case 5:     return "Old version of terminal";
        case 6:     return "No connection";
        case 7:     return "Not enough rights";
        case 8:     return "Too frequent requests";
        case 9:     return "Malfunctional operation";
        case 64:    return "Account disabled";
        case 65:    return "Invalid account";
        case 128:   return "Trade timeout";
        case 129:   return "Invalid price";
        case 130:   return "Invalid stops";
        case 131:   return "Invalid volume";
        case 132:   return "Market closed";
        case 133:   return "Trade disabled";
        case 134:   return "Not enough money";
        case 135:   return "Price changed";
        case 136:   return "No prices";
        case 137:   return "Broker busy";
        case 138:   return "Requotes";
        case 139:   return "Order locked";
        case 140:   return "Long positions only";
        case 141:   return "Too many requests";
        case 145:   return "Modification denied";
        case 146:   return "Trade context busy";
        case 147:   return "Expirations denied";
        case 148:   return "Too many orders";
        case 149:   return "Hedge prohibited";
        case 150:   return "Closing prohibited";
        case 4001:  return "Internal error";
        case 4002:  return "Wrong parameter";
        case 4003:  return "Internal error";
        case 4004:  return "Not enough memory";
        case 4005:  return "Object has no memory";
        case 4006:  return "No memory";
        case 4007:  return "Unresolved function";
        case 4008:  return "Invalid function pointer";
        case 4009:  return "No memory";
        case 4010:  return "String format error";
        case 4011:  return "Internal error";
        case 4012:  return "Invalid array";
        case 4013:  return "Incorrect array";
        case 4014:  return "Array limit exceeded";
        case 4015:  return "Internal error";
        case 4016:  return "Invalid date";
        case 4017:  return "String too long";
        case 4018:  return "Internal error";
        case 4019:  return "String concatenation error";
        case 4020:  return "Template error";
        case 4021:  return "Internal error";
        case 4022:  return "Unknown error";
        case 4023:  return "Internal error";
        case 4024:  return "Internal error";
        case 4025:  return "Internal error";
        case 4026:  return "Not initialized string";
        case 4027:  return "Invalid array";
        case 4028:  return "Array limit exceeded";
        case 4029:  return "Internal error";
        case 4030:  return "Internal error";
        case 4050:  return "Invalid function";
        case 4051:  return "Invalid function";
        case 4052:  return "Invalid function";
        case 4053:  return "Invalid function";
        case 4054:  return "Invalid function";
        case 4055:  return "Custom indicator error";
        case 4056:  return "Arrays are incompatible";
        case 4057:  return "Error processing array";
        case 4058:  return "Incorrect array";
        case 4059:  return "Incompatible arrays";
        case 4060:  return "Array required";
        case 4061:  return "Number of elements required";
        case 4062:  return "Array resize error";
        case 4063:  return "Unknown symbol";
        case 4064:  return "Not initialized";
        case 4065:  return "Cannot load";
        case 4066:  return "Cannot load";
        case 4067:  return "Cannot load";
        case 4068:  return "Cannot load";
        case 4069:  return "Cannot load";
        case 4070:  return "Cannot load";
        case 4071:  return "Invalid object";
        case 4072:  return "Unknown object property";
        case 4073:  return "Object is not exist";
        case 4074:  return "Unknown object type";
        case 4075:  return "No object name";
        case 4076:  return "Object has no name";
        case 4077:  return "Array resize error";
        case 4078:  return "Array resize error";
        case 4079:  return "Array resize error";
        case 4080:  return "String concatenation error";
        case 4081:  return "String concatenation error";
        case 4082:  return "String concatenation error";
        case 4083:  return "String concatenation error";
        case 4084:  return "String concatenation error";
        case 4085:  return "String concatenation error";
        case 4086:  return "String concatenation error";
        case 4087:  return "String concatenation error";
        case 4088:  return "String concatenation error";
        case 4089:  return "String concatenation error";
        case 4090:  return "String concatenation error";
        case 4091:  return "String concatenation error";
        case 4092:  return "String concatenation error";
        case 4093:  return "String concatenation error";
        case 4094:  return "String concatenation error";
        case 4095:  return "String concatenation error";
        case 4096:  return "String concatenation error";
        case 4097:  return "String concatenation error";
        case 4098:  return "String concatenation error";
        case 4099:  return "String concatenation error";
        case 4100:  return "String concatenation error";
        case 4101:  return "String concatenation error";
        case 4102:  return "String concatenation error";
        case 4103:  return "String concatenation error";
        case 4104:  return "String concatenation error";
        case 4105:  return "String concatenation error";
        case 4106:  return "String concatenation error";
        case 4107:  return "String concatenation error";
        case 4108:  return "String concatenation error";
        case 4109:  return "String concatenation error";
        case 4110:  return "String concatenation error";
        case 4111:  return "String concatenation error";
        case 4112:  return "String concatenation error";
        case 4113:  return "String concatenation error";
        case 4114:  return "String concatenation error";
        case 4115:  return "String concatenation error";
        case 4116:  return "String concatenation error";
        case 4117:  return "String concatenation error";
        case 4118:  return "String concatenation error";
        case 4119:  return "String concatenation error";
        case 4120:  return "String concatenation error";
        case 4121:  return "String concatenation error";
        case 4122:  return "String concatenation error";
        case 4123:  return "String concatenation error";
        case 4124:  return "String concatenation error";
        case 4125:  return "String concatenation error";
        case 4126:  return "String concatenation error";
        case 4127:  return "String concatenation error";
        case 4128:  return "String concatenation error";
        case 4129:  return "String concatenation error";
        case 4130:  return "String concatenation error";
        case 4131:  return "String concatenation error";
        case 4100:  return "No error";
        case 4101:  return "Wrong file handle";
        case 4102:  return "Wrong file handle";
        case 4103:  return "Wrong file handle";
        case 4104:  return "File not found";
        case 4105:  return "Wrong file handle";
        case 4106:  return "No file handle";
        case 4107:  return "No file handle";
        case 4108:  return "No file handle";
        case 4109:  return "File not found";
        case 4110:  return "No file handle";
        case 4111:  return "File not found";
        case 4112:  return "File not found";
        case 4113:  return "Wrong file handle";
        case 4114:  return "File not found";
        case 4115:  return "Wrong file handle";
        case 4201:  return "Object is not exist";
        case 4202:  return "Object is not exist";
        case 4203:  return "Object is not exist";
        case 4204:  return "Object is not exist";
        case 4205:  return "Object is not exist";
        case 4206:  return "Object is not exist";
        case 4207:  return "Object is not exist";
        case 4208:  return "Object is not exist";
        case 4209:  return "Object is not exist";
        case 4210:  return "Object is not exist";
        case 4211:  return "Object is not exist";
        case 4212:  return "Object is not exist";
        case 4213:  return "Object is not exist";
        case 4214:  return "Object is not exist";
        case 4215:  return "Object is not exist";
        case 4216:  return "Object is not exist";
        case 4217:  return "Object is not exist";
        case 4218:  return "Object is not exist";
        case 4219:  return "Object is not exist";
        case 4220:  return "Object is not exist";
        case 4221:  return "Object is not exist";
        case 4222:  return "Object is not exist";
        case 4223:  return "Object is not exist";
        case 4224:  return "Object is not exist";
        case 4225:  return "Object is not exist";
        case 4226:  return "Object is not exist";
        case 4227:  return "Object is not exist";
        case 4228:  return "Object is not exist";
        case 4229:  return "Object is not exist";
        case 4230:  return "Object is not exist";
        case 4231:  return "Object is not exist";
        case 4232:  return "Object is not exist";
        case 4233:  return "Object is not exist";
        case 4234:  return "Object is not exist";
        case 4235:  return "Object is not exist";
        case 4236:  return "Object is not exist";
        case 4237:  return "Object is not exist";
        case 4238:  return "Object is not exist";
        case 4239:  return "Object is not exist";
        case 4240:  return "Object is not exist";
        case 4241:  return "Object is not exist";
        case 4242:  return "Object is not exist";
        case 4243:  return "Object is not exist";
        case 4244:  return "Object is not exist";
        case 4245:  return "Object is not exist";
        case 4246:  return "Object is not exist";
        case 4247:  return "Object is not exist";
        case 4248:  return "Object is not exist";
        case 4249:  return "Object is not exist";
        case 4250:  return "Object is not exist";
        case 4251:  return "Object is not exist";
        case 4252:  return "Object is not exist";
        case 4253:  return "Object is not exist";
        case 4254:  return "Object is not exist";
        case 4255:  return "Object is not exist";
        case 4256:  return "Object is not exist";
        case 4257:  return "Object is not exist";
        case 4258:  return "Object is not exist";
        case 4259:  return "Object is not exist";
        case 4260:  return "Object is not exist";
        case 4261:  return "Object is not exist";
        case 4262:  return "Object is not exist";
        case 4263:  return "Object is not exist";
        case 4264:  return "Object is not exist";
        case 4265:  return "Object is not exist";
        case 4266:  return "Object is not exist";
        case 4267:  return "Object is not exist";
        case 4268:  return "Object is not exist";
        case 4269:  return "Object is not exist";
        case 4270:  return "Object is not exist";
        case 4271:  return "Object is not exist";
        case 4272:  return "Object is not exist";
        case 4273:  return "Object is not exist";
        case 4274:  return "Object is not exist";
        case 4275:  return "Object is not exist";
        case 4276:  return "Object is not exist";
        case 4277:  return "Object is not exist";
        case 4278:  return "Object is not exist";
        case 4279:  return "Object is not exist";
        case 4280:  return "Object is not exist";
        case 4281:  return "Object is not exist";
        case 4282:  return "Object is not exist";
        case 4283:  return "Object is not exist";
        case 4284:  return "Object is not exist";
        case 4285:  return "Object is not exist";
        case 4286:  return "Object is not exist";
        case 4287:  return "Object is not exist";
        case 4288:  return "Object is not exist";
        case 4289:  return "Object is not exist";
        case 4290:  return "Object is not exist";
        case 4291:  return "Object is not exist";
        case 4292:  return "Object is not exist";
        case 4293:  return "Object is not exist";
        case 4294:  return "Object is not exist";
        case 4295:  return "Object is not exist";
        case 4296:  return "Object is not exist";
        case 4297:  return "Object is not exist";
        case 4298:  return "Object is not exist";
        case 4299:  return "Object is not exist";
        case 4300:  return "Object is not exist";
        case 4301:  return "Object is not exist";
        case 4302:  return "Object is not exist";
        case 4303:  return "Object is not exist";
        case 4304:  return "Object is not exist";
        case 4305:  return "Object is not exist";
        case 4306:  return "Object is not exist";
        case 4307:  return "Object is not exist";
        case 4308:  return "Object is not exist";
        case 4309:  return "Object is not exist";
        case 4310:  return "Object is not exist";
        case 4311:  return "Object is not exist";
        case 4312:  return "Object is not exist";
        case 4313:  return "Object is not exist";
        case 4314:  return "Object is not exist";
        case 4315:  return "Object is not exist";
        case 4316:  return "Object is not exist";
        case 4317:  return "Object is not exist";
        case 4318:  return "Object is not exist";
        case 4319:  return "Object is not exist";
        case 4320:  return "Object is not exist";
        case 4321:  return "Object is not exist";
        case 4322:  return "Object is not exist";
        case 4323:  return "Object is not exist";
        case 4324:  return "Object is not exist";
        case 4325:  return "Object is not exist";
        case 4326:  return "Object is not exist";
        case 4327:  return "Object is not exist";
        case 4328:  return "Object is not exist";
        case 4329:  return "Object is not exist";
        case 4330:  return "Object is not exist";
        case 4331:  return "Object is not exist";
        case 4332:  return "Object is not exist";
        case 4333:  return "Object is not exist";
        case 4334:  return "Object is not exist";
        case 4335:  return "Object is not exist";
        case 4336:  return "Object is not exist";
        case 4337:  return "Object is not exist";
        case 4338:  return "Object is not exist";
        case 4339:  return "Object is not exist";
        case 4340:  return "Object is not exist";
        case 4341:  return "Object is not exist";
        case 4342:  return "Object is not exist";
        case 4343:  return "Object is not exist";
        case 4344:  return "Object is not exist";
        case 4345:  return "Object is not exist";
        case 4346:  return "Object is not exist";
        case 4347:  return "Object is not exist";
        case 4348:  return "Object is not exist";
        case 4349:  return "Object is not exist";
        case 4350:  return "Object is not exist";
        case 4351:  return "Object is not exist";
        case 4352:  return "Object is not exist";
        case 4353:  return "Object is not exist";
        case 4354:  return "Object is not exist";
        case 4355:  return "Object is not exist";
        case 4356:  return "Object is not exist";
        case 4357:  return "Object is not exist";
        case 4358:  return "Object is not exist";
        case 4359:  return "Object is not exist";
        case 4360:  return "Object is not exist";
        case 4361:  return "Object is not exist";
        case 4362:  return "Object is not exist";
        case 4363:  return "Object is not exist";
        case 4364:  return "Object is not exist";
        case 4365:  return "Object is not exist";
        case 4366:  return "Object is not exist";
        case 4367:  return "Object is not exist";
        case 4368:  return "Object is not exist";
        case 4369:  return "Object is not exist";
        case 4370:  return "Object is not exist";
        case 4371:  return "Object is not exist";
        case 4372:  return "Object is not exist";
        case 4373:  return "Object is not exist";
        case 4374:  return "Object is not exist";
        case 4375:  return "Object is not exist";
        case 4376:  return "Object is not exist";
        case 4377:  return "Object is not exist";
        case 4378:  return "Object is not exist";
        case 4379:  return "Object is not exist";
        case 4380:  return "Object is not exist";
        case 4381:  return "Object is not exist";
        case 4382:  return "Object is not exist";
        case 4383:  return "Object is not exist";
        case 4384:  return "Object is not exist";
        case 4385:  return "Object is not exist";
        case 4386:  return "Object is not exist";
        case 4387:  return "Object is not exist";
        case 4388:  return "Object is not exist";
        case 4389:  return "Object is not exist";
        case 4390:  return "Object is not exist";
        case 4391:  return "Object is not exist";
        case 4392:  return "Object is not exist";
        case 4393:  return "Object is not exist";
        case 4394:  return "Object is not exist";
        case 4395:  return "Object is not exist";
        case 4396:  return "Object is not exist";
        case 4397:  return "Object is not exist";
        case 4398:  return "Object is not exist";
        case 4399:  return "Object is not exist";
        case 4400:  return "Object is not exist";
        case 4401:  return "Object is not exist";
        case 4402:  return "Object is not exist";
        case 4403:  return "Object is not exist";
        case 4404:  return "Object is not exist";
        case 4405:  return "Object is not exist";
        case 4406:  return "Object is not exist";
        case 4407:  return "Object is not exist";
        case 4408:  return "Object is not exist";
        case 4409:  return "Object is not exist";
        case 4410:  return "Object is not exist";
        case 4411:  return "Object is not exist";
        case 4412:  return "Object is not exist";
        case 4413:  return "Object is not exist";
        case 4414:  return "Object is not exist";
        case 4415:  return "Object is not exist";
        case 4416:  return "Object is not exist";
        case 4417:  return "Object is not exist";
        case 4418:  return "Object is not exist";
        case 4419:  return "Object is not exist";
        case 4420:  return "Object is not exist";
        case 4421:  return "Object is not exist";
        case 4422:  return "Object is not exist";
        case 4423:  return "Object is not exist";
        case 4424:  return "Object is not exist";
        case 4425:  return "Object is not exist";
        case 4426:  return "Object is not exist";
        case 4427:  return "Object is not exist";
        case 4428:  return "Object is not exist";
        case 4429:  return "Object is not exist";
        case 4430:  return "Object is not exist";
        case 4431:  return "Object is not exist";
        case 4432:  return "Object is not exist";
        case 4433:  return "Object is not exist";
        case 4434:  return "Object is not exist";
        case 4435:  return "Object is not exist";
        case 4436:  return "Object is not exist";
        case 4437:  return "Object is not exist";
        case 4438:  return "Object is not exist";
        case 4439:  return "Object is not exist";
        case 4440:  return "Object is not exist";
        case 4441:  return "Object is not exist";
        case 4442:  return "Object is not exist";
        case 4443:  return "Object is not exist";
        case 4444:  return "Object is not exist";
        case 4445:  return "Object is not exist";
        case 4446:  return "Object is not exist";
        case 4447:  return "Object is not exist";
        case 4448:  return "Object is not exist";
        case 4449:  return "Object is not exist";
        case 4450:  return "Object is not exist";
        case 4451:  return "Object is not exist";
        case 4452:  return "Object is not exist";
        case 4453:  return "Object is not exist";
        case 4454:  return "Object is not exist";
        case 4455:  return "Object is not exist";
        case 4456:  return "Object is not exist";
        case 4457:  return "Object is not exist";
        case 4458:  return "Object is not exist";
        case 4459:  return "Object is not exist";
        case 4460:  return "Object is not exist";
        case 4461:  return "Object is not exist";
        case 4462:  return "Object is not exist";
        case 4463:  return "Object is not exist";
        case 4464:  return "Object is not exist";
        case 4465:  return "Object is not exist";
        case 4466:  return "Object is not exist";
        case 4467:  return "Object is not exist";
        case 4468:  return "Object is not exist";
        case 4469:  return "Object is not exist";
        case 4470:  return "Object is not exist";
        case 4471:  return "Object is not exist";
        case 4472:  return "Object is not exist";
        case 4473:  return "Object is not exist";
        case 4474:  return "Object is not exist";
        case 4475:  return "Object is not exist";
        case 4476:  return "Object is not exist";
        case 4477:  return "Object is not exist";
        case 4478:  return "Object is not exist";
        case 4479:  return "Object is not exist";
        case 4480:  return "Object is not exist";
        case 4481:  return "Object is not exist";
        case 4482:  return "Object is not exist";
        case 4483:  return "Object is not exist";
        case 4484:  return "Object is not exist";
        case 4485:  return "Object is not exist";
        case 4486:  return "Object is not exist";
        case 4487:  return "Object is not exist";
        case 4488:  return "Object is not exist";
        case 4489:  return "Object is not exist";
        case 4490:  return "Object is not exist";
        case 4491:  return "Object is not exist";
        case 4492:  return "Object is not exist";
        case 4493:  return "Object is not exist";
        case 4494:  return "Object is not exist";
        case 4495:  return "Object is not exist";
        case 4496:  return "Object is not exist";
        case 4497:  return "Object is not exist";
        case 4498:  return "Object is not exist";
        case 4499:  return "Object is not exist";
        case 4500:  return "Object is not exist";
        default:    return "Unknown error";
    }
}

// Check for critical errors after file operations
bool WriteToFile(string filename, string data) {
    ResetLastError();

    int handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_ANSI, '\t');

    if(handle == INVALID_HANDLE) {
        Print("File open error: ", _LastError);
        return false;
    }

    FileWriteString(handle, data);
    FileClose(handle);

    if(_LastError != 0) {
        Print("File write error: ", _LastError);
        return false;
    }

    return true;
}
```

**Common Use Cases:**
- Debugging failed operations
- Logging error conditions
- Implementing retry logic
- User-friendly error messages
- Program flow control based on errors

**Reset Mechanism:**
```mql5
// Clear last error
ResetLastError();  // Sets _LastError to 0

// Now perform operation and check new error
SomeOperation();
if(_LastError != 0) {
    // Handle error specific to this operation
}
```

---

## Program State Variables

### _StopFlag

**Description:** A flag indicating whether the program has been requested to stop by the client terminal

**Data Type:** `bool`

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Used to detect external stop requests
- Allows graceful program termination
- Critical for long-running operations and loops

**Values:**
- `false` (0): Program running normally
- `true` (!= 0): Terminal has requested program to stop

**When Stop Flag is Set:**
- Expert Advisor removed from chart
- Indicator removed from chart
- Script interrupted by user
- Terminal shutdown
- Account changed
- Symbol period changed

**Code Example:**

```mql5
// Long-running operation with stop flag check
void LongRunningOperation() {
    for(int i = 0; i < 1000000; i++) {
        // Check if stop requested
        if(_StopFlag) {
            Print("Operation stopped by user at iteration ", i);
            return;  // Exit gracefully
        }

        // Perform work
        ProcessData(i);

        // Check periodically (e.g., every 100 iterations)
        if(i % 100 == 0) {
            if(_StopFlag) {
                Print("Stopping after ", i, " iterations");
                Cleanup();
                return;
            }
        }
    }
}

// Indicator with long calculations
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
    // Check stop flag at start
    if(_StopFlag) return(0);

    for(int i = prev_calculated; i < rates_total && !_StopFlag; i++) {
        // Expensive calculation
        CalculateIndicator(i);

        // Check stop flag periodically
        if(_StopFlag) {
            Print("Calculation interrupted at bar ", i);
            return(prev_calculated);  // Return previous state
        }
    }

    return(rates_total);
}

// Data processing loop
void ProcessLargeDataset() {
    int totalItems = 100000;

    for(int i = 0; i < totalItems; i++) {
        if(_StopFlag) {
            Print("Processing stopped at item ", i, " of ", totalItems);
            SaveProgress(i);
            return;
        }

        ProcessItem(i);
    }
}

// Trading loop with stop flag
void OnTick() {
    if(_StopFlag) {
        Print("Stop flag set, skipping tick");
        return;
    }

    // Trading logic...
}

// Timed operation with stop flag
void TimedOperation(int maxSeconds) {
    datetime startTime = TimeCurrent();

    while((TimeCurrent() - startTime) < maxSeconds) {
        if(_StopFlag) {
            Print("Operation stopped by user");
            return;
        }

        // Perform work
        DoWork();

        Sleep(100);  // Small delay
    }
}

// Optimization pass processing
void ProcessOptimizationPass() {
    while(MoreDataAvailable()) {
        if(_StopFlag) {
            Print("Optimization pass interrupted");
            SaveResults();
            return;
        }

        ProcessNextData();
    }
}
```

**Common Use Cases:**
- Graceful shutdown of long-running operations
- Saving state before termination
- Data cleanup on exit
- Preventing data corruption
- User-cancelable operations

**IMPORTANT:** Always check `_StopFlag` in loops and long-running operations to prevent the program from hanging when the user tries to remove it.

---

### _UninitReason

**Description:** The code of the reason for program deinitialization (unloading)

**Data Type:** `int`

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Used in `OnDeinit()` event handler
- Determines why the program is being terminated
- Allows appropriate cleanup based on termination reason

**Deinitialization Reason Codes:**

| Constant | Value | Description |
|----------|-------|-------------|
| `REASON_PROGRAM` | 0 | Expert Advisor script completed its work (for scripts) |
| `REASON_REMOVE` | 1 | Program removed from chart |
| `REASON_RECOMPILE` | 2 | Program recompiled |
| `REASON_CHARTCHANGE` | 3 | Symbol or period changed on chart |
| `REASON_CHARTCLOSE` | 4 | Chart closed |
| `REASON_PARAMETERS` | 5 | Input parameters changed by user |
| `REASON_ACCOUNT` | 6 | Account changed (login to another account) |
| `REASON_TEMPLATE` | 7 | Another template applied to chart |
| `REASON_INITFAILED` | 8 | `OnInit()` handler returned a non-zero value |
| `REASON_CLOSE` | 9 | Terminal closed |
| `REASON_OBJECT` | 10 | Object removed (for objects that call programs) |
| `REASON_UNDEFINED` | 11 | Undefined reason |
| `REASON_RELOGIN` | 12 | Reconnect to trade server (account changed) |

**Code Example:**

```mql5
// Basic deinitialization handling
void OnDeinit(const int reason) {
    int uninitReason = _UninitReason;  // Same as 'reason' parameter

    switch(uninitReason) {
        case REASON_REMOVE:
            Print("Expert Advisor removed from chart");
            break;
        case REASON_RECOMPILE:
            Print("Expert Advisor recompiled - reloading");
            break;
        case REASON_CHARTCHANGE:
            Print("Symbol or period changed");
            break;
        case REASON_CHARTCLOSE:
            Print("Chart closed");
            break;
        case REASON_PARAMETERS:
            Print("Input parameters changed");
            break;
        case REASON_ACCOUNT:
            Print("Account changed - need to reinitialize");
            break;
        case REASON_TEMPLATE:
            Print("New template applied");
            break;
        case REASON_INITFAILED:
            Print("Initialization failed");
            break;
        case REASON_CLOSE:
            Print("Terminal closing");
            break;
        default:
            Print("Unknown deinitialization reason: ", uninitReason);
            break;
    }
}

// Conditional cleanup based on reason
void OnDeinit(const int reason) {
    if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE || reason == REASON_CLOSE) {
        // Permanent removal - delete all objects
        ObjectsDeleteAll(0, 0, -1);
        Comment("");  // Clear chart comment
    }
    else if(reason == REASON_RECOMPILE) {
        // Temporary removal - preserve state
        SaveStateToGlobalVariables();
    }
    else if(reason == REASON_PARAMETERS) {
        // Parameters changed - reinitialize with new values
        Print("Parameters changed, recalculating...");
    }
    else if(reason == REASON_CHARTCHANGE) {
        // Symbol/period changed - adjust settings
        Print("Chart changed, updating indicator handles");
    }
}

// Indicator deinitialization
int indicatorHandle = INVALID_HANDLE;

int OnInit() {
    indicatorHandle = iMA(_Symbol, _Period, 14, 0, MODE_SMA, PRICE_CLOSE);
    return(indicatorHandle == INVALID_HANDLE ? INIT_FAILED : INIT_SUCCEEDED);
}

void OnDeinit(const int reason) {
    // Release indicator handle for most reasons
    if(reason != REASON_RECOMPILE) {
        if(indicatorHandle != INVALID_HANDLE) {
            IndicatorRelease(indicatorHandle);
            indicatorHandle = INVALID_HANDLE;
        }
    }

    // Log reason
    Print("Deinitialized: ", GetDeinitReasonString(reason));
}

string GetDeinitReasonString(int reason) {
    switch(reason) {
        case REASON_PROGRAM:    return "Program completed";
        case REASON_REMOVE:     return "Removed from chart";
        case REASON_RECOMPILE:  return "Recompiled";
        case REASON_CHARTCHANGE: return "Chart changed";
        case REASON_CHARTCLOSE: return "Chart closed";
        case REASON_PARAMETERS: return "Parameters changed";
        case REASON_ACCOUNT:    return "Account changed";
        case REASON_TEMPLATE:   return "Template applied";
        case REASON_INITFAILED: return "Init failed";
        case REASON_CLOSE:      return "Terminal closed";
        case REASON_OBJECT:     return "Object removed";
        case REASON_UNDEFINED:  return "Undefined";
        case REASON_RELOGIN:    return "Relogin";
        default:                return "Unknown (" + IntegerToString(reason) + ")";
    }
}

// Save state on recompile
void OnDeinit(const int reason) {
    if(reason == REASON_RECOMPILE || reason == REASON_PARAMETERS) {
        // Save current state
        GlobalVariableSet("EA_State_LastRun", TimeCurrent());
        GlobalVariableSet("EA_State_Trades", GetTotalTrades());
        Print("State saved for reload");
    }

    if(reason == REASON_REMOVE) {
        // Final cleanup
        DeleteAllObjects();
        ClearGlobalVariables();
        Print("EA removed, cleanup complete");
    }
}

// Email notification on removal
void OnDeinit(const int reason) {
    if(reason == REASON_REMOVE) {
        string message = StringFormat(
            "EA %s removed from %s at %s\nTrades today: %d\nProfit: %.2f",
            MQL5InfoString(MQL5_PROGRAM_NAME),
            _Symbol,
            TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES),
            GetTradesCount(),
            GetDailyProfit()
        );

        SendNotification(message);
        // Or SendMail("EA Removed", message);
    }
}

// Chart cleanup helper
void CleanChartOnRemoval(const int reason) {
    // Only clean up on permanent removal
    if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE) {
        // Remove all objects created by this program
        string prefix = MQL5InfoString(MQL5_PROGRAM_NAME) + "_";

        for(int i = ObjectsTotal(0, 0, -1) - 1; i >= 0; i--) {
            string name = ObjectName(0, i);
            if(StringFind(name, prefix) == 0) {
                ObjectDelete(0, name);
            }
        }

        Comment("");  // Clear chart comment
    }
}

// Full example with comprehensive handling
void OnDeinit(const int reason) {
    Print("--- Deinitialization Started ---");
    Print("Reason: ", GetDeinitReasonString(reason));

    // Always save statistics
    SaveTradingStatistics();

    // Conditional cleanup
    switch(reason) {
        case REASON_REMOVE:
        case REASON_CHARTCLOSE:
        case REASON_CLOSE:
            // Permanent removal - full cleanup
            ReleaseAllResources();
            DeleteAllObjects();
            ClearChart();
            SendRemovalNotification(reason);
            break;

        case REASON_RECOMPILE:
        case REASON_PARAMETERS:
            // Temporary removal - preserve state
            SaveCurrentState();
            ReleaseHandles();
            break;

        case REASON_CHARTCHANGE:
            // Chart changed - update settings
            UpdateIndicatorHandles();
            break;

        case REASON_ACCOUNT:
            // Account changed - reinitialize
            ResetAccountData();
            break;

        default:
            // Other reasons - basic cleanup
            ReleaseHandles();
            break;
    }

    Print("--- Deinitialization Complete ---");
}
```

**Common Use Cases:**
- Conditional cleanup based on removal reason
- Saving state before recompile
- Sending notifications on removal
- Logging deinitialization causes
- Preserving data across reloads
- Releasing resources appropriately

**Note:** The `reason` parameter in `OnDeinit(const int reason)` contains the same value as `_UninitReason`. Both can be used interchangeably.

---

## Indicator Variables

### _AppliedTo

**Description:** The type of price data or other data used for indicator calculation

**Data Type:** `ENUM_APPLIED_VOLUME` or `int`

**Availability:** Custom Indicators only

**Usage Context:**
- Used in custom indicators to determine data source
- Set via `#property indicator_plot_name` or when creating indicators
- Affects which price series is used for calculations

**Applied To Values:**

**For Standard Indicators:**

| Constant | Value | Description |
|----------|-------|-------------|
| `PRICE_CLOSE` | 1 | Close price |
| `PRICE_OPEN` | 0 | Open price |
| `PRICE_HIGH` | 2 | High price |
| `PRICE_LOW` | 3 | Low price |
| `PRICE_MEDIAN` | 4 | Median price (high+low)/2 |
| `PRICE_TYPICAL` | 5 | Typical price (high+low+close)/3 |
| `PRICE_WEIGHTED` | 6 | Weighted close (high+low+close+close)/4 |

**For Volume Indicators:**

| Constant | Value | Description |
|----------|-------|-------------|
| `VOLUME_TICK` | 0 | Tick volume |
| `VOLUME_REAL` | 1 | Real volume (if available) |

**Code Example:**

```mql5
// Indicator that uses _AppliedTo
#property indicator_plots   1
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrBlue

input ENUM_APPLIED_PRICE AppliedPrice = PRICE_CLOSE;  // User can choose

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
    // Get the applied price type
    int appliedTo = _AppliedTo;  // Reflects the user's choice

    // Calculate indicator based on applied price
    for(int i = prev_calculated; i < rates_total; i++) {
        double price;

        switch(appliedTo) {
            case PRICE_CLOSE:
                price = close[i];
                break;
            case PRICE_OPEN:
                price = open[i];
                break;
            case PRICE_HIGH:
                price = high[i];
                break;
            case PRICE_LOW:
                price = low[i];
                break;
            case PRICE_MEDIAN:
                price = (high[i] + low[i]) / 2.0;
                break;
            case PRICE_TYPICAL:
                price = (high[i] + low[i] + close[i]) / 3.0;
                break;
            case PRICE_WEIGHTED:
                price = (high[i] + low[i] + close[i] + close[i]) / 4.0;
                break;
            default:
                price = close[i];
                break;
        }

        // Use price in calculation
        Buffer[i] = CalculateIndicatorValue(price, i);
    }

    return(rates_total);
}

// Creating an indicator handle with applied price
int CreateMovingAverage(ENUM_APPLIED_PRICE appliedPrice) {
    int handle = iMA(
        _Symbol,           // Symbol
        _Period,           // Timeframe
        14,                // Period
        0,                 // Shift
        MODE_SMA,          // MA Method
        appliedPrice       // Applied price
    );

    return handle;
}

// Usage in Expert Advisor
int maCloseHandle;
int maTypicalHandle;

int OnInit() {
    // Create MA on close price
    maCloseHandle = iMA(_Symbol, _Period, 14, 0, MODE_SMA, PRICE_CLOSE);

    // Create MA on typical price
    maTypicalHandle = iMA(_Symbol, _Period, 14, 0, MODE_SMA, PRICE_TYPICAL);

    if(maCloseHandle == INVALID_HANDLE || maTypicalHandle == INVALID_HANDLE) {
        return INIT_FAILED;
    }

    return INIT_SUCCEEDED;
}

// Helper function to get applied price name
string GetAppliedPriceName(ENUM_APPLIED_PRICE price) {
    switch(price) {
        case PRICE_CLOSE:    return "Close";
        case PRICE_OPEN:     return "Open";
        case PRICE_HIGH:     return "High";
        case PRICE_LOW:      return "Low";
        case PRICE_MEDIAN:   return "Median";
        case PRICE_TYPICAL:  return "Typical";
        case PRICE_WEIGHTED: return "Weighted";
        default:             return "Unknown";
    }
}

// Multi-timeframe indicator with applied price
input ENUM_APPLIED_PRICE InpAppliedPrice = PRICE_CLOSE;
input int InpMAPeriod = 14;

int maHandle;

int OnInit() {
    maHandle = iMA(_Symbol, _Period, InpMAPeriod, 0, MODE_SMA, InpAppliedPrice);

    if(maHandle == INVALID_HANDLE) {
        Print("Error creating MA indicator: ", _LastError);
        return INIT_FAILED;
    }

    Print("Created MA on ", GetAppliedPriceName(InpAppliedPrice));
    return INIT_SUCCEEDED;
}
```

**Common Use Cases:**
- Custom indicator development
- Multi-price analysis
- User-selectable price source
- Flexible indicator calculations
- Technical analysis systems

**Note:** `_AppliedTo` is primarily used in custom indicators. When creating indicators via `iMA()`, `iRSI()`, etc., you specify the applied price as a parameter.

---

## System Variables

### _RandomSeed

**Description:** The current state of the pseudo-random number generator

**Data Type:** `int`

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Used with `MathRand()` and `MathSrand()` functions
- Controls random number generation sequence
- Can be set for reproducible random sequences

**Key Points:**
- `_RandomSeed` changes when `MathRand()` is called
- `MathSrand()` sets the initial seed value
- Same seed produces same random sequence
- Default seed is initialized by the terminal

**Code Example:**

```mql5
// Basic random number generation
void GenerateRandomNumbers() {
    // Set seed for reproducible sequence
    MathSrand(123);  // Sets _RandomSeed

    Print("Random sequence with seed 123:");
    for(int i = 0; i < 5; i++) {
        int randomValue = MathRand();
        Print("Random ", i, ": ", randomValue, " (seed: ", _RandomSeed, ")");
    }
}

// Generate number in range
int RandomInRange(int min, int max) {
    return min + (MathRand() % (max - min + 1));
}

// Usage
void OnTick() {
    // Random lot size between 0.1 and 0.5
    double minLot = 0.1;
    double maxLot = 0.5;
    double lotStep = 0.1;

    int steps = (int)((maxLot - minLot) / lotStep);
    double lot = minLot + (RandomInRange(0, steps) * lotStep);

    Print("Random lot size: ", lot);
}

// Random delay
void RandomDelay(int minMs, int maxMs) {
    int delay = RandomInRange(minMs, maxMs);
    Sleep(delay);
}

// Random position sizing
double GetRandomLotSize() {
    double lots[] = {0.1, 0.2, 0.3, 0.5, 1.0};
    int index = RandomInRange(0, ArraySize(lots) - 1);
    return lots[index];
}

// Shuffle array
void ShuffleArray(double &arr[]) {
    int size = ArraySize(arr);

    for(int i = size - 1; i > 0; i--) {
        int j = RandomInRange(0, i);

        // Swap
        double temp = arr[i];
        arr[i] = arr[j];
        arr[j] = temp;
    }
}

// Random walk simulation
double SimulateRandomWalk(int steps, double volatility) {
    double price = 1.0;

    for(int i = 0; i < steps; i++) {
        // Random direction: -1 or +1
        int direction = (RandomInRange(0, 1) * 2) - 1;

        // Random magnitude
        double magnitude = (MathRand() / 32767.0) * volatility;

        price += direction * magnitude;
    }

    return price;
}

// Monte Carlo simulation
void MonteCarloSimulation(int simulations = 1000) {
    double results[];
    ArrayResize(results, simulations);

    // Use timestamp as seed for unique sequence
    MathSrand((int)TimeCurrent());

    for(int i = 0; i < simulations; i++) {
        results[i] = SimulateRandomWalk(100, 0.01);
    }

    // Calculate statistics
    double sum = 0;
    for(int i = 0; i < simulations; i++) {
        sum += results[i];
    }
    double average = sum / simulations;

    Print("Monte Carlo average after ", simulations, " simulations: ", average);
}

// Test with reproducible random sequence
void TestStrategy() {
    // Use fixed seed for reproducible testing
    MathSrand(42);

    // Run test - will always produce same results
    for(int i = 0; i < 10; i++) {
        double price = SimulateRandomWalk(100, 0.01);
        Print("Simulation ", i, ": ", price);
    }
}

// Random entry timing
bool ShouldEnterTrade() {
    // 10% chance to enter on any given tick
    int randomValue = MathRand() % 100;
    return (randomValue < 10);
}

// Random take profit level
double CalculateRandomTakeProfit(double entryPrice) {
    // Random TP between 20 and 100 points
    int tpPoints = RandomInRange(20, 100);
    return entryPrice + (tpPoints * _Point);
}
```

**Common Use Cases:**
- Monte Carlo simulations
- Random strategy testing
- Game-like mechanics in EAs
- Randomized entry/exit timing
- Shuffle algorithms
- Sampling and selection

**Note:** The random number generator in MQL5 is a simple linear congruential generator. For serious statistical applications, consider using better algorithms or external libraries.

---

### _IsX64

**Description:** Indicates whether the terminal is running in 64-bit mode

**Data Type:** `int` (bool-like)

**Availability:** EA, Indicator, Script, Service

**Usage Context:**
- Platform detection for compatibility
- Memory management decisions
- Conditional compilation or logic
- 64-bit-specific features

**Values:**
- `0`: 32-bit terminal
- `!= 0` (typically 1): 64-bit terminal

**Code Example:**

```mql5
// Check terminal architecture
void CheckArchitecture() {
    if(_IsX64) {
        Print("Running on 64-bit terminal");
    }
    else {
        Print("Running on 32-bit terminal");
    }
}

// Memory allocation based on architecture
void AllocateMemory() {
    int largeArraySize;

    if(_IsX64) {
        // 64-bit can handle more memory
        largeArraySize = 10000000;  // 10 million elements
    }
    else {
        // 32-bit more conservative
        largeArraySize = 1000000;   // 1 million elements
    }

    double largeArray[];
    ArrayResize(largeArray, largeArraySize);

    Print("Allocated ", largeArraySize, " elements on ",
          _IsX64 ? "64-bit" : "32-bit", " terminal");
}

// Logging with architecture info
void LogSystemInfo() {
    Print("=== System Information ===");
    Print("Terminal: ", TerminalInfoString(TERMINAL_NAME));
    Print("Version: ", TerminalInfoString(TERMINAL_VERSION));
    Print("Architecture: ", _IsX64 ? "x64" : "x86");
    Print("OS: ", TerminalInfoString(TERMINAL_OS));
    Print("CPU: ", TerminalInfoInteger(TERMINAL_CPU_CORES), " cores");
    Print("Memory: ", TerminalInfoInteger(TERMINAL_MEMORY_AVAILABLE), " MB");
    Print("========================");
}

// Conditional optimization
void OptimizedCalculation() {
    const int dataSize = 1000000;
    double data[];
    ArrayResize(data, dataSize);

    // Initialize data
    for(int i = 0; i < dataSize; i++) {
        data[i] = MathRand();
    }

    // Use larger blocks on 64-bit for better performance
    int blockSize = _IsX64 ? 10000 : 1000;

    datetime startTime = GetMicrosecondCount();

    for(int i = 0; i < dataSize; i += blockSize) {
        int end = MathMin(i + blockSize, dataSize);
        ProcessDataBlock(data, i, end);
    }

    datetime endTime = GetMicrosecondCount();
    Print("Calculation time on ", _IsX64 ? "64-bit" : "32-bit",
          ": ", (endTime - startTime) / 1000, " ms");
}

void ProcessDataBlock(double &data[], int start, int end) {
    for(int i = start; i < end; i++) {
        data[i] = MathSqrt(data[i]);
    }
}

// DLL loading considerations
#import "mylibrary.dll"
    void SomeFunction();
#import

void LoadLibrary() {
    if(_IsX64) {
        Print("Loading 64-bit DLL");
        // DLL must be in MQL5\Libraries\x64\ folder
        SomeFunction();
    }
    else {
        Print("Loading 32-bit DLL");
        // DLL must be in MQL5\Libraries\ folder
        SomeFunction();
    }
}

// Memory limit warnings
void CheckMemoryUsage() {
    long memUsed = TerminalInfoInteger(TERMINAL_MEMORY_USED);
    long memAvailable = TerminalInfoInteger(TERMINAL_MEMORY_AVAILABLE);

    if(_IsX64) {
        // 64-bit can use more memory
        if(memUsed > memAvailable * 0.8) {
            Print("Warning: High memory usage on 64-bit terminal");
        }
    }
    else {
        // 32-bit limited to ~2GB
        if(memUsed > 1500) {  // 1.5GB
            Print("Warning: Approaching 32-bit memory limit");
        }
    }
}

// Array size limits
bool AllocateArray(int size) {
    double array[];

    if(!ArrayResize(array, size)) {
        Print("Failed to allocate ", size, " elements");
        return false;
    }

    if(_IsX64) {
        Print("Allocated ", size, " elements on 64-bit (",
              (size * sizeof(double)) / (1024 * 1024), " MB)");
    }
    else {
        // 32-bit has stricter limits
        if(size > 100000000) {  // 100 million
            Print("Warning: Large array on 32-bit may cause issues");
        }
    }

    return true;
}

// Save architecture-specific settings
void SaveSettings() {
    string filename = _IsX64 ? "settings_x64.bin" : "settings_x86.bin";

    int handle = FileOpen(filename, FILE_WRITE|FILE_BIN);
    if(handle != INVALID_HANDLE) {
        // Write settings...
        FileClose(handle);
        Print("Settings saved for ", _IsX64 ? "64-bit" : "32-bit");
    }
}

// Initialization message
int OnInit() {
    Print("==========================================");
    Print("Expert Advisor: ", MQL5InfoString(MQL5_PROGRAM_NAME));
    Print("Version: ", MQL5InfoString(MQL5_PROGRAM_VERSION));
    Print("Architecture: ", _IsX64 ? "x64 (64-bit)" : "x86 (32-bit)");
    Print("Terminal: ", TerminalInfoString(TERMINAL_NAME),
          " ", TerminalInfoString(TERMINAL_VERSION));
    Print("Account: ", AccountInfoInteger(ACCOUNT_LOGIN),
          " ", AccountInfoString(ACCOUNT_CURRENCY));
    Print("==========================================");

    return INIT_SUCCEEDED;
}
```

**Common Use Cases:**
- Architecture-specific optimizations
- Memory management strategies
- DLL path selection
- Conditional feature enablement
- Diagnostic logging
- Performance tuning

**IMPORTANT:** Most modern MQL5 terminals are 64-bit. 32-bit terminals are rare but may exist on older systems. Always test on both architectures if compatibility is required.

---

## Comparison with Function Calls

Predefined variables are faster than their function equivalents because they provide direct memory access without function call overhead.

### Performance Comparison

```mql5
// Predefined variable (FAST)
string symbol1 = _Symbol;       // Direct memory access

// Function call (SLOWER)
string symbol2 = Symbol();      // Function call overhead

// Predefined variable (FAST)
int period1 = _Period;          // Direct memory access

// Function call (SLOWER)
int period2 = Period();         // Function call overhead

// Predefined variable (FAST)
double point1 = _Point;         // Direct memory access

// Function call (SLOWER)
double point2 = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

// Predefined variable (FAST)
int digits1 = _Digits;          // Direct memory access

// Function call (SLOWER)
int digits2 = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
```

### Benchmark Example

```mql5
void BenchmarkSymbolAccess() {
    int iterations = 10000000;
    string value;

    datetime start1 = GetMicrosecondCount();
    for(int i = 0; i < iterations; i++) {
        value = _Symbol;  // Predefined variable
    }
    datetime end1 = GetMicrosecondCount();

    datetime start2 = GetMicrosecondCount();
    for(int i = 0; i < iterations; i++) {
        value = Symbol();  // Function call
    }
    datetime end2 = GetMicrosecondCount();

    Print("_Symbol:  ", (end1 - start1) / 1000, " ms");
    Print("Symbol(): ", (end2 - start2) / 1000, " ms");
    Print("Speedup:  ", (double)(end2 - start2) / (end1 - start1), "x");
}

// Typical results:
// _Symbol:  ~50 ms
// Symbol(): ~200 ms
// Speedup:  ~4x faster
```

### When to Use Each

**Use predefined variables when:**
- Performance is critical
- Accessing frequently in loops
- Simple, straightforward access needed
- Current chart data only

**Use function calls when:**
- Accessing data for other symbols
- Need dynamic data retrieval
- Accessing properties not in predefined variables
- Need additional functionality

```mql5
// Good: Use predefined for current symbol
string current = _Symbol;

// Good: Use function for other symbols
string other = "GBPUSD";
double point = SymbolInfoDouble(other, SYMBOL_POINT);

// Good: Use predefined in tight loop
for(int i = 0; i < 1000000; i++) {
    double price = Close[i];  // Uses current symbol
    // Process...
}

// Good: Use function for different symbol
for(int i = 0; i < 1000000; i++) {
    double price = iClose("EURUSD", PERIOD_CURRENT, i);
    // Process...
}
```

---

## Best Practices

### 1. Use Predefined Variables for Performance

```mql5
// GOOD: Fast
void OnTick() {
    double point = _Point;  // Local copy
    for(int i = 0; i < 1000; i++) {
        double sl = Ask - (500 * point);  // Use local copy
    }
}

// AVOID: Slower
void OnTick() {
    for(int i = 0; i < 1000; i++) {
        double sl = Ask - (500 * _Point);  // Repeated access
    }
}
```

### 2. Always Check _LastError After Critical Operations

```mql5
// GOOD: Check errors
ResetLastError();
int handle = iMA(_Symbol, _Period, 14, 0, MODE_SMA, PRICE_CLOSE);
if(handle == INVALID_HANDLE) {
    Print("Error: ", _LastError);
    return INIT_FAILED;
}

// GOOD: Reset before operation
ResetLastError();
bool result = OrderSend(request, result);
if(!result) {
    Print("Order failed: ", _LastError);
}
```

### 3. Check _StopFlag in Long Loops

```mql5
// GOOD: Check stop flag
for(int i = 0; i < 1000000; i++) {
    if(_StopFlag) {
        Print("Stopped at ", i);
        return;
    }
    // Process...
}

// GOOD: Periodic checks
for(int i = 0; i < 1000000; i++) {
    ProcessItem(i);
    if(i % 1000 == 0 && _StopFlag) {
        SaveProgress(i);
        return;
    }
}
```

### 4. Use _Digits for Price Normalization

```mql5
// GOOD: Normalize properly
double price = NormalizeDouble(1.123456789, _Digits);

// GOOD: Compare with tolerance
bool PricesEqual(double p1, double p2) {
    double tolerance = _Point;
    return MathAbs(p1 - p2) <= tolerance;
}
```

### 5. Handle _UninitReason Appropriately

```mql5
// GOOD: Conditional cleanup
void OnDeinit(const int reason) {
    if(reason == REASON_REMOVE) {
        // Full cleanup
        DeleteAllObjects();
    }
    else if(reason == REASON_RECOMPILE) {
        // Save state
        SaveState();
    }
}
```

### 6. Leverage _Symbol for Multi-Symbol EAs

```mql5
// GOOD: Use _Symbol dynamically
void OnTick() {
    if(_Symbol == "EURUSD") {
        // EURUSD logic
    }
    else if(_Symbol == "GBPUSD") {
        // GBPUSD logic
    }
}
```

### 7. Use _Period for Timeframe-Specific Logic

```mql5
// GOOD: Timeframe-based strategy
void OnTick() {
    if(_Period == PERIOD_M1) {
        // Scalping
    }
    else if(_Period >= PERIOD_H4) {
        // Swing trading
    }
}
```

---

## Performance Considerations

### Memory Access

- **Predefined variables**: Direct memory access, no overhead
- **Function calls**: Stack frame creation, parameter passing, return value handling

### Compilation Optimization

```mql5
// Compiler can optimize predefined variable access
double value = _Point * 100;  // May be calculated at compile time

// Function calls always executed at runtime
double value = SymbolInfoDouble(_Symbol, SYMBOL_POINT) * 100;
```

### Loop Optimization

```mql5
// Cache predefined variables in tight loops
void FastLoop() {
    double point = _Point;  // Cache once
    int digits = _Digits;

    for(int i = 0; i < 1000000; i++) {
        double price = NormalizeDouble(i * point, digits);
        // Process...
    }
}
```

### Profiling

```mql5
// Profile your code to verify performance
void ProfileAccess() {
    int iterations = 1000000;

    // Time predefined variable
    datetime start = GetMicrosecondCount();
    for(int i = 0; i < iterations; i++) {
        string s = _Symbol;
    }
    datetime end = GetMicrosecondCount();
    Print("_Symbol: ", (end - start) / 1000, " ms");

    // Time function call
    start = GetMicrosecondCount();
    for(int i = 0; i < iterations; i++) {
        string s = Symbol();
    }
    end = GetMicrosecondCount();
    Print("Symbol(): ", (end - start) / 1000, " ms");
}
```

---

## Common Pitfalls

### 1. Using Predefined Variables in Libraries

```mql5
// WRONG: Library doesn't have predefined variables
// library.mqh
void LibraryFunction() {
    string s = _Symbol;  // ERROR: _Symbol not defined in library
}

// CORRECT: Pass symbol as parameter
// library.mqh
void LibraryFunction(string symbol) {
    string s = symbol;  // OK
}

// Main program
#include <library.mqh>
void OnTick() {
    LibraryFunction(_Symbol);  // Pass from main program
}
```

### 2. Assuming Predefined Variables Change

```mql5
// WRONG: Assuming _Period changes
if(_Period == PERIOD_H1) {
    Sleep(60000);  // Wait a minute
    // _Period is STILL PERIOD_H1 - it doesn't change!
}

// CORRECT: Check current timeframe if needed
ENUM_TIMEFRAMES tf = Period();  // Function always returns current
```

### 3. Not Normalizing Prices

```mql5
// WRONG: Comparing unnormalized prices
double price = 1.123456789;
double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
if(price == bid) {  // May fail due to precision
    // ...
}

// CORRECT: Normalize to _Digits
double price = NormalizeDouble(1.123456789, _Digits);
double bid = NormalizeDouble(SymbolInfoDouble(_Symbol, SYMBOL_BID), _Digits);
if(price == bid) {  // Better
    // ...
}
```

### 4. Forgetting to Reset _LastError

```mql5
// WRONG: Not resetting error
SomeFunction1();
if(_LastError != 0) { /* Handle error */ }
SomeFunction2();
if(_LastError != 0) { /* May get old error from SomeFunction1 */ }

// CORRECT: Reset before each operation
ResetLastError();
SomeFunction1();
if(_LastError != 0) { /* Handle error */ }

ResetLastError();
SomeFunction2();
if(_LastError != 0) { /* Handle error */ }
```

### 5. Not Checking _StopFlag in Long Operations

```mql5
// WRONG: No stop flag check
void ProcessData() {
    for(int i = 0; i < 10000000; i++) {
        // Long operation - user can't stop it!
        ProcessItem(i);
    }
}

// CORRECT: Check stop flag
void ProcessData() {
    for(int i = 0; i < 10000000; i++) {
        if(_StopFlag) {
            Print("Stopped at ", i);
            return;
        }
        ProcessItem(i);
    }
}
```

---

## See Also

### Core Documentation

- **[Language Basics](basics.md)** - MQL5 syntax, operators, and basic concepts
- **[Runtime](runtime.md)** - Program execution, compilation, and lifecycle
- **[Variables](variables.md)** - Variable declaration, scope, and types

### Related Topics

- **[Event Handlers](event_handlers.md)** - OnInit, OnDeinit, OnTick, and other event functions
- **[Common Functions](common_functions.md)** - ResetLastError, GetLastError, and utility functions
- **[Account Information](account_info.md)** - Account properties and trading conditions
- **[Market Information](market_info.md)** - Symbol properties and price data
- **[Trading Functions](trading_functions.md)** - Order, position, and trade management

### Specific Features

- **[Technical Indicators](indicators.md)** - Built-in and custom indicators
- **[Custom Indicators](custom_indicators.md)** - Creating custom indicators with _AppliedTo
- **[Object Functions](object_functions.md)** - Graphical objects and chart operations

---

## Quick Reference

### Variable Summary Table

| Variable | Type | Availability | Modifiable | Description |
|----------|------|--------------|------------|-------------|
| `_Symbol` | `string` | All | No | Current symbol name |
| `_Period` | `ENUM_TIMEFRAMES` | All | No | Current timeframe |
| `_Point` | `double` | All | No | Point value |
| `_Digits` | `int` | All | No | Number of decimal places |
| `_LastError` | `int` | All | Yes (via ResetLastError) | Last error code |
| `_StopFlag` | `bool` | All | No | Program stop flag |
| `_UninitReason` | `int` | All | No | Deinitialization reason |
| `_AppliedTo` | `int`/`ENUM_APPLIED_PRICE` | Indicators | No | Applied price type |
| `_RandomSeed` | `int` | All | Indirectly (via MathSrand) | Random seed state |
| `_IsX64` | `int` | All | No | 64-bit terminal flag |

### Common Patterns

```mql5
// Get current symbol and timeframe
string sym = _Symbol;
ENUM_TIMEFRAMES tf = _Period;

// Normalize price
double price = NormalizeDouble(value, _Digits);

// Calculate with points
double sl = Ask - (500 * _Point);

// Error handling
ResetLastError();
SomeOperation();
if(_LastError != 0) {
    // Handle error
}

// Graceful stop
for(int i = 0; i < count; i++) {
    if(_StopFlag) return;
    // Work...
}

// Deinitialization
void OnDeinit(const int reason) {
    if(reason == REASON_REMOVE) {
        // Cleanup
    }
}
```

---

**Official Documentation:** [Predefined Variables](https://www.mql5.com/en/docs/predefined)

**See Also:**
- [Predefined Variables - Common APIs](https://www.mql5.com/en/book/common/environment/env_variables)
- [Moving from MQL4](https://www.mql5.com/en/docs/migration)
