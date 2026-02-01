# Check Functions

This section contains functions for checking various conditions and states.

## Table of Contents

- [TerminalInfoInteger](#terminalinfointeger)
- [TerminalInfoDouble](#terminalinfodouble)
- [TerminalInfoString](#terminalinfostring)
- [See Also](#see-also)

## TerminalInfoInteger

Returns the value of a corresponding terminal property.

```mql5
int TerminalInfoInteger(
   int property_id  // Property identifier
   );
```

**Properties:**
- `TERMINAL_BUILD` - Terminal build number
- `TERMINAL_COMMUNITY_BALANCE` - Balance in MQL5 Community
- `TERMINAL_COMMUNITY_CONNECTION` - Connection to MQL5 Community
- `TERMINAL_CONNECTED` - Connection to trade server
- `TERMINAL_DLLS_ALLOWED` - Allowed DLL imports
- `TERMINAL_TRADE_ALLOWED` - Allowed trade operations
- `TERMINAL_MAXBARS` - Max bars in chart
- `TERMINAL_MQ5_ALLOWED` - Allowed import of MQL5 functions
- `TERMINAL_CODEPAGE` - Code page
- `TERMINAL_CPU_CORES` - Number of CPU cores
- `TERMINAL_DISK_SPACE` - Free disk space
- `TERMINAL_MEMORY_PHYSICAL` - Physical memory
- `TERMINAL_MEMORY_TOTAL` - Total memory available
- `TERMINAL_MEMORY_AVAILABLE` - Memory available for MQL5 program
- `TERMINAL_SCREEN_DPI` - Screen DPI
- `TERMINAL_SCREEN_X` - Screen width in pixels
- `TERMINAL_SCREEN_Y` - Screen height in pixels
- `TERMINAL_X` - Terminal window width
- `TERMINAL_Y` - Terminal window height
- `TERMINAL_LEFT` - Left coordinate
- `TERMINAL_TOP` - Top coordinate
- `TERMINAL_LEFT_VISIBLE` - Visible left coordinate
- `TERMINAL_TOP_VISIBLE` - Visible top coordinate
- `TERMINAL_LANGUAGE` - Terminal language ID
- `TERMINAL_COMPANY` - Company name
- `TERMINAL_NAME` - Terminal name
- `TERMINAL_PATH` - Terminal data folder path
- `TERMINAL_DATA_PATH` - Common data folder path
- `TERMINAL_COMMONDATA_PATH` - Common folder path
- `TERMINAL_BUILD_DATE` - Build date
- `TERMINAL_VERSION` - Terminal version
- `TERMINAL_VERSION_MAJOR` - Major version
- `TERMINAL_VERSION_MINOR` - Minor version
- `TERMINAL_VERSION_PATCH` - Patch version
- `TERMINAL_VERSION_STRING` - Version as string

## TerminalInfoDouble

Returns the value of a corresponding terminal property (double).

```mql5
double TerminalInfoDouble(
   int property_id  // Property identifier
   );
```

## TerminalInfoString

Returns the value of a corresponding terminal property (string).

```mql5
string TerminalInfoString(
   int property_id  // Property identifier
   );
```

**Properties:**
- `TERMINAL_LANGUAGE` - Language of the terminal
- `TERMINAL_COMPANY` - Company name
- `TERMINAL_NAME` - Terminal name
- `TERMINAL_PATH` - Path to the terminal data folder
- `TERMINAL_DATA_PATH` - Path to the common folder of all terminals
- `TERMINAL_COMMONDATA_PATH` - Common folder path for all client terminals

## MQL5InfoInteger

See [MQL5 Programs](mql5_programs.md) for details.

## SymbolInfoInteger

Returns information about a specified symbol.

```mql5
long SymbolInfoInteger(
   string name,      // Symbol name
   int prop_id       // Property identifier
   );
```

**Example:**
```mql5
if(SymbolInfoInteger(Symbol(), SYMBOL_VISIBLE))
  {
   Print("Symbol is visible in Market Watch");
  }
```

## GetLastError

Returns the code of the last error.

```mql5
int GetLastError();
```

**Return Value:**
Error code. After the call, the last error code is reset to 0.

**Example:**
```mql5
int handle = FileOpen("test.txt", FILE_READ);
if(handle == INVALID_HANDLE)
  {
   Print("File open error: ", GetLastError());
  }
```

## ResetLastError

Resets the code of the last error to zero.

```mql5
void ResetLastError();
```

**Note:**
It is recommended to call ResetLastError() before a function call if you intend to check for errors afterwards.

## IsStopped

Checks if the program has been commanded to stop its operation.

```mql5
bool IsStopped();
```

**Return Value:**
Returns true if the program has been stopped (Expert Advisor removed from chart, script terminated, terminal shutdown), otherwise false.

**Example:**
```mql5
for(int i = 0; i < 1000000; i++)
  {
   if(IsStopped())
     {
      Print("Operation was stopped");
      break;
     }
   //--- do some heavy calculation
  }
```

## IsTesting

Checks if the program is running in the Strategy Tester.

```mql5
bool IsTesting();
```

## IsVisualMode

Checks if visual mode is enabled in the Strategy Tester.

```mql5
bool IsVisualMode();
```

## IsOptimization

Checks if optimization is running in the Strategy Tester.

```mql5
bool IsOptimization();
```

## IsConnected

Checks connection to the trade server.

```mql5
bool IsConnected();
```

## IsDemo

Checks if the account is a demo account.

```mql5
bool IsDemo();
```

## IndicatorBuffers

Checks the number of indicator buffers.

```mql5
int IndicatorBuffers(int count);
```

**Parameters:**
- `count` - Number of buffers

**Return Value:**
Returns the number of buffers allocated for the indicator.

## IndicatorCounted

Returns the number of bars that have not changed since the last indicator call.

```mql5
int IndicatorCounted();
```

**Return Value:**
Number of bars that have not changed since the last indicator call.

**Note:**
This function is deprecated. Use prev_calculated parameter in OnCalculate() instead.
