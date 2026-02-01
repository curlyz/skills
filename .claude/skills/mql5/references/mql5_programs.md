# MQL5 Programs

This section describes functions used for working with MQL5 programs.

## MQL5InfoInteger

Returns the value of a specified property of the MQL5 program.

```mql5
int MQL5InfoInteger(
   int property_id  // Property identifier
   );
```

**Parameters:**
- `property_id`: [Property identifier](https://www.mql5.com/en/docs/constants/environment_state/mql5infointeger)

**Properties:**
- `MQL5_PROGRAM_TYPE` - Program type (EXPERT, SCRIPT, INDICATOR)
- `MQL5_PROGRAM_NAME` - Program name (string)
- `MQL5_TESTER` - Program is running in Strategy Tester
- `MQL5_PROFILER` - Program is running in Profiler
- `MQL5_VISUAL_MODE` - Program is running in visual mode
- `MQL5_OPTIMIZATION` - Program is running during optimization
- `MQL5_TRADE_ALLOWED` - Trade is allowed for the program
- `MQL5_DLLS_ALLOWED` - DLL function calls are allowed
- `MQL5_TERMINAL_TYPE` - Terminal type (0-MetaTrader 5, 4-MetaTrader 4)
- `MQL5_TERMINAL_BUILD` - Terminal build number
- `MQL5_TERMINAL_COMPANY` - Terminal company name (string)
- `MQL5_TERMINAL_VERSION` - Terminal version
- `MQL5_TERMINAL_LANGUAGE` - Terminal language (string)
- `MQL5_PROGRAM_VERSION` - Program version (string)
- `MQL5_PROGRAM_AUTHOR` - Program author (string)
- `MQL5_PROGRAM_ACCOUNTING` - Accounting type (0-netting, 1-hedging)

## MQL5InfoString

Returns the value of a specified string property of the MQL5 program.

```mql5
string MQL5InfoString(
   int property_id  // Property identifier
   );
```

**Example:**
```mql5
string program_name = MQL5InfoString(MQL5_PROGRAM_NAME);
Print("Program name: ", program_name);
```

## MQL5SetInteger

Sets the value of a specified property of the MQL5 program.

```mql5
bool MQL5SetInteger(
   int property_id,  // Property identifier
   int value         // Value
   );
```

**Note:**
Not all properties can be changed during program execution.

## Program Types

- `PROGRAM_EXPERT` - Expert Advisor
- `PROGRAM_SCRIPT` - Script
- `PROGRAM_INDICATOR` - Custom indicator

**Example:**
```mql5
if(MQL5InfoInteger(MQL5_PROGRAM_TYPE) == PROGRAM_EXPERT)
  {
   Print("This is an Expert Advisor");
  }
```

## Program Execution

MQL5 programs have different execution characteristics:

**Expert Advisors:**
- Run continuously while attached to a chart
- Can handle events (OnTick, OnTimer, OnChartEvent, etc.)
- Can be stopped/removed manually

**Scripts:**
- Execute once and then stop
- Run on the thread where they were started
- Cannot handle OnTick events (only OnStart)
- Automatically removed after execution

**Custom Indicators:**
- Run continuously while attached to a chart
- Recalculate on each tick or when new data arrives
- Cannot trade
- Handle OnCalculate and OnChartEvent events
