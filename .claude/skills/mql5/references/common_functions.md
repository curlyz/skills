---
title: Common Functions
source: https://www.mql5.com/en/docs/common
category: Utilities
---

# Common Functions

## Table of Contents

- [Overview](#overview)
- [Alert Functions](#alert-functions)
  - [Alert()](#alert)
  - [Comment()](#comment)
  - [Print()](#print)
  - [PrintFormat()](#printformat)
- [Dialog Functions](#dialog-functions)
  - [MessageBox()](#messagebox)
- [Timing Functions](#timing-functions)
  - [Sleep()](#sleep)
  - [GetTickCount()](#gettickcount)
  - [GetTickCount64()](#gettickcount64)
  - [GetMicrosecondCount()](#getmicrosecondcount)
  - [PeriodSeconds()](#periodseconds)
- [Program Control Functions](#program-control-functions)
  - [ExpertRemove()](#expertremove)
  - [TerminalClose()](#terminalclose)
  - [DebugBreak()](#debugbreak)
- [Notification Functions](#notification-functions)
  - [SendNotification()](#sendnotification)
  - [PlaySound()](#playsound)
- [Error Handling Functions](#error-handling-functions)
  - [ResetLastError()](#resetlasterror)
  - [SetUserError()](#setusererror)
  - [SetReturnError()](#setreturnerror)
- [Memory Management](#memory-management)
  - [ZeroMemory()](#zeromemory)
  - [CheckPointer()](#checkpointer)
  - [GetPointer()](#getpointer)
- [Cryptographic Functions](#cryptographic-functions)
  - [CryptEncode()](#cryptencode)
  - [CryptDecode()](#cryptdecode)
- [Resource Functions](#resource-functions)
  - [ResourceCreate()](#resourcecreate)
  - [ResourceFree()](#resourcefree)
  - [ResourceReadImage()](#resourcereadimage)
  - [ResourceSave()](#resourcesave)
- [Tester Functions](#tester-functions)
  - [TesterStop()](#testerstop)
  - [TesterStatistics()](#testerstatistics)
  - [TesterHideIndicators()](#testerhideindicators)
  - [TesterDeposit()](#testerdeposit)
  - [TesterWithdrawal()](#testerwithdrawal)
- [Other Functions](#other-functions)
  - [TranslateKey()](#translatekey)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [See Also](#see-also)

---

## Overview

Common functions in MQL5 provide general-purpose utilities that don't belong to any specialized category. These functions are essential for:

- **User communication** (Alert, Comment, Print, MessageBox)
- **Program control** (ExpertRemove, Sleep)
- **Timing and measurement** (GetTickCount, GetMicrosecondCount)
- **Error handling** (ResetLastError, GetLastError)
- **Notifications** (PlaySound, SendNotification)
- **Memory management** (ZeroMemory, CheckPointer)
- **Cryptographic operations** (CryptEncode, CryptDecode)
- **Resource management** (ResourceCreate, ResourceFree)
- **Tester control** (TesterStop, TesterStatistics)

These functions are used in almost every MQL5 program, making them fundamental to Expert Advisor, indicator, and script development.

---

## Alert Functions

### Alert()

Displays a message window with user-defined information. The window is modal and blocks execution until the user closes it.

#### Syntax

```mql5
void Alert(
    argument,     // First value (any simple type)
    ...           // Subsequent values (optional)
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `argument` | any | First value to display. Can be any simple type. |
| `...` | any | Optional subsequent values (up to 64 parameters) |

**Note**: Arrays cannot be passed directly. Output array elements individually.

**Note**: Double type values are displayed with 8 decimal digits.

#### Return Value

None (void).

#### Remarks

- Opens a separate dialog window that blocks program execution until closed
- Multiple parameters are separated by spaces in the output
- The window has an "OK" button to dismiss
- Audio alert is played automatically

#### Examples

```mql5
// Simple alert
Alert("Order opened successfully");

// Alert with multiple values
Alert("Symbol: ", Symbol(), " Bid: ", Bid, " Ask: ", Ask);

// Alert with formatted data
double profit = 1250.50;
Alert("Current profit: $", DoubleToString(profit, 2));

// Warning: Do NOT pass arrays directly
double arr[5] = {1, 2, 3, 4, 5};
// Wrong: Alert(arr);  // This will cause an error
// Correct:
for(int i = 0; i < 5; i++) {
    Alert("arr[", i, "] = ", arr[i]);
}
```

---

### Comment()

Outputs a comment in the top-left corner of the chart. Unlike Alert(), it doesn't block execution and can display dynamic information.

#### Syntax

```mql5
void Comment(
    argument,     // First value (any simple type)
    ...           // Subsequent values (optional)
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `argument` | any | First value to display. Can be any simple type. |
| `...` | any | Optional subsequent values |

**Note**: Arrays cannot be passed directly. Output elements individually.

#### Return Value

None (void).

#### Remarks

- Displays text in the top-left corner of the chart
- Multiple calls to Comment() replace the previous comment
- Use an empty string `Comment("")` to clear the comment
- Supports newline character `\n` for multi-line display
- Does NOT play sound or block execution

#### Examples

```mql5
// Simple comment
Comment("Waiting for entry signal...");

// Multi-line comment with trade information
Comment("Account Balance: ", AccountInfoDouble(ACCOUNT_BALANCE), "\n",
        "Equity: ", AccountInfoDouble(ACCOUNT_EQUITY), "\n",
        "Open Positions: ", PositionsTotal());

// Dynamic updating comment in OnTick()
void OnTick() {
    static int tickCount = 0;
    tickCount++;

    Comment("Ticks processed: ", tickCount, "\n",
            "Current Bid: ", Bid, "\n",
            "Current Ask: ", Ask);
}

// Clear the comment
Comment("");
```

---

### Print()

Outputs a message to the Experts log (Journal tab in Toolbox). This is the standard logging method in MQL5.

#### Syntax

```mql5
void Print(
    argument,     // First value (any simple type)
    ...           // Subsequent values (optional)
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `argument` | any | First value to display. Can be any simple type. |
| `...` | any | Optional subsequent values |

**Note**: Arrays cannot be passed directly. Output elements individually.

#### Return Value

None (void).

#### Remarks

- Writes to the Experts log (Journal tab)
- Includes timestamp with each entry
- Multiple parameters are separated by spaces
- Does NOT block execution or play sound
- Print() is preferred over Alert() for debugging (non-blocking)

#### Examples

```mql5
// Simple logging
Print("Expert Advisor initialized");

// Logging with multiple values
Print("Order #", orderTicket, " opened at price ", orderPrice);

// Logging error information
if(!OrderOpen(...)) {
    Print("Order open failed. Error: ", GetLastError());
}

// Debug logging
Print("Debug: variable x = ", x, ", variable y = ", y);

// Logging array elements
double arr[5] = {1.1, 2.2, 3.3, 4.4, 5.5};
string output = "";
for(int i = 0; i < 5; i++) {
    output += StringFormat("%.2f ", arr[i]);
}
Print("Array contents: ", output);
```

---

### PrintFormat()

Formats and prints sets of symbols and values to the Experts log according to a preset format. Similar to printf() in C/C++.

#### Syntax

```mql5
void PrintFormat(
    const string format,     // Format string with placeholders
    ...                      // Values to format (optional)
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `format` | string | Format string containing format specifiers |
| `...` | any | Values to be formatted according to the format string |

#### Format Specifiers

| Specifier | Type | Description |
|-----------|------|-------------|
| `%d` | int | Decimal integer |
| `%u` | uint | Unsigned decimal integer |
| `%f` | double | Floating-point number |
| `%.nf` | double | Floating-point with n decimal places |
| `%s` | string | String |
| `%c` | uchar | Character |
| `%x` | int | Hexadecimal (lowercase) |
| `%X` | int | Hexadecimal (uppercase) |

#### Return Value

None (void).

#### Remarks

- Use PrintFormat() when you need specific output formatting
- More precise control over number formatting than Print()
- Particularly useful for formatting real numbers with specific precision

#### Examples

```mql5
// Format with fixed decimal places
double price = 1.23456789;
PrintFormat("Price: %.5f", price);  // Output: Price: 1.23457

// Multiple values
int quantity = 100;
double total = 1234.5678;
PrintFormat("Qty: %d, Total: %.2f", quantity, total);
// Output: Qty: 100, Total: 1234.57

// Hexadecimal output
int colorValue = 255;
PrintFormat("Color in hex: 0x%X", colorValue);
// Output: Color in hex: 0xFF

// String formatting
string symbol = "EURUSD";
PrintFormat("Trading %s with lot size %.2f", symbol, 0.1);
// Output: Trading EURUSD with lot size 0.10

// Time formatting
datetime now = TimeCurrent();
PrintFormat("Current time: %s", TimeToString(now, TIME_DATE|TIME_SECONDS));
```

---

## Dialog Functions

### MessageBox()

Creates, displays, and manages a message box dialog window. Provides interactive user prompts with various button combinations.

#### Syntax

```mql5
int MessageBox(
    const string text,                          // Message text
    const string caption=NULL,                  // Window title
    int flags=0,                                // Button and icon types
    int hwnd=0                                  // Handle of parent window
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `text` | string | Message text to display |
| `caption` | string | Window title (NULL = program name) |
| `flags` | int | Combination of button types, icons, and behavior flags |
| `hwnd` | int | Parent window handle (0 = current chart window) |

#### Button Flags (choose one)

| Flag | Value | Description |
|------|-------|-------------|
| `MB_OK` | 0 | OK button only |
| `MB_OKCANCEL` | 1 | OK and Cancel buttons |
| `MB_ABORTRETRYIGNORE` | 2 | Abort, Retry, and Ignore buttons |
| `MB_YESNOCANCEL` | 3 | Yes, No, and Cancel buttons |
| `MB_YESNO` | 4 | Yes and No buttons |
| `MB_RETRYCANCEL` | 5 | Retry and Cancel buttons |

#### Icon Flags (optional, can be combined with buttons)

| Flag | Value | Description |
|------|-------|-------------|
| `MB_ICONWARNING` | 0x30 | Exclamation icon |
| `MB_ICONERROR` | 0x10 | Stop-sign icon |
| `MB_ICONINFORMATION` | 0x40 | Lowercase "i" icon |
| `MB_ICONQUESTION` | 0x20 | Question-mark icon |

#### Default Button Flags

| Flag | Value | Description |
|------|-------|-------------|
| `MB_DEFBUTTON1` | 0x000 | First button is default |
| `MB_DEFBUTTON2` | 0x100 | Second button is default |
| `MB_DEFBUTTON3` | 0x200 | Third button is default |
| `MB_DEFBUTTON4` | 0x300 | Fourth button is default |

#### Return Values

| Return Code | Value | Button Pressed |
|-------------|-------|----------------|
| `IDOK` | 1 | OK |
| `IDCANCEL` | 2 | Cancel |
| `IDABORT` | 3 | Abort |
| `IDRETRY` | 4 | Retry |
| `IDIGNORE` | 5 | Ignore |
| `IDYES` | 6 | Yes |
| `IDNO` | 7 | No |

#### Return Value

Returns one of the ID constants above indicating which button was pressed.

#### Remarks

- **IMPORTANT**: MessageBox() does NOT work in indicators (always returns -1)
- Works in Expert Advisors and scripts
- Blocks execution until user responds
- Cannot be called during backtesting in Strategy Tester

#### Examples

```mql5
// Simple confirmation dialog
int result = MessageBox("Do you want to continue?", "Confirm", MB_YESNO | MB_ICONQUESTION);
if(result == IDYES) {
    Print("User clicked Yes");
} else {
    Print("User clicked No");
}

// Error message with icon
MessageBox("Failed to open order. Check your settings!", "Error", MB_OK | MB_ICONERROR);

// Warning with Cancel option
int response = MessageBox("This action cannot be undone. Proceed?", "Warning", MB_OKCANCEL | MB_ICONWARNING);
if(response == IDCANCEL) {
    return;  // User cancelled
}

// Complex dialog with custom default button
int choice = MessageBox(
    "Choose an action:",
    "Select Option",
    MB_ABORTRETRYIGNORE | MB_ICONINFORMATION | MB_DEFBUTTON2  // Default = Retry
);

switch(choice) {
    case IDABORT:  Print("User selected Abort");  break;
    case IDRETRY:  Print("User selected Retry");  break;
    case IDIGNORE: Print("User selected Ignore"); break;
}

// Warning: Does NOT work in indicators
#property indicator_chart_window
int OnCalculate(...) {
    // This will NOT work - always returns -1
    int result = MessageBox("Test", "Test", MB_OK);
    return(rates_total);
}
```

---

## Timing Functions

### Sleep()

Suspends execution of the current Expert Advisor or script for a specified interval.

#### Syntax

```mql5
void Sleep(
    int milliseconds     // Pause duration in milliseconds
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `milliseconds` | int | Sleep duration in milliseconds |

#### Return Value

None (void).

#### Remarks

- **IMPORTANT**: Sleep() cannot be used in indicators (causes critical error)
- Works in Expert Advisors and scripts
- Pauses execution for the specified duration
- Minimum sleep is approximately 10-15 milliseconds due to system timer resolution
- Sleeping EA can be removed from chart by user during Sleep()

#### Examples

```mql5
// Wait 1 second
Sleep(1000);

// Wait 5 seconds
Sleep(5000);

// Pause before retry
bool success = false;
for(int i = 0; i < 3; i++) {
    success = OrderOpen(...);
    if(success) break;

    Print("Attempt ", i+1, " failed. Retrying in 2 seconds...");
    Sleep(2000);
}

// Time-delayed operations
void OnTick() {
    static datetime lastTradeTime = 0;

    // Wait at least 60 seconds between trades
    if(TimeCurrent() - lastTradeTime < 60) {
        return;
    }

    // Execute trade
    if(OpenTrade()) {
        lastTradeTime = TimeCurrent();
    }
}
```

---

### GetTickCount()

Returns the number of milliseconds that have elapsed since the system was started.

#### Syntax

```mql5
uint GetTickCount();
```

#### Parameters

None.

#### Return Value

Number of milliseconds since system start as `uint` (unsigned 32-bit integer).

#### Remarks

- Counter wraps around to zero after approximately 49.7 days (2^32 milliseconds)
- Not affected by system time changes
- Resolution is typically 10-15 milliseconds
- Use GetTickCount64() for longer-running measurements

#### Examples

```mql5
// Measure execution time
uint startTime = GetTickCount();

// Perform some operation
for(int i = 0; i < 10000; i++) {
    // Some calculation
}

uint elapsed = GetTickCount() - startTime;
Print("Operation took ", elapsed, " milliseconds");

// Simple timer
void OnTick() {
    static uint lastTickTime = 0;
    uint currentTime = GetTickCount();

    if(currentTime - lastTickTime > 5000) {  // 5 seconds
        Print("5 seconds have passed since last check");
        lastTickTime = currentTime;
    }
}

// Performance comparison
uint start1 = GetTickCount();
MethodA();
uint time1 = GetTickCount() - start1;

uint start2 = GetTickCount();
MethodB();
uint time2 = GetTickCount() - start2;

Print("MethodA: ", time1, "ms, MethodB: ", time2, "ms");
```

---

### GetTickCount64()

Returns the number of milliseconds that have elapsed since the system was started (64-bit version).

#### Syntax

```mql5
ulong GetTickCount64();
```

#### Parameters

None.

#### Return Value

Number of milliseconds since system start as `ulong` (unsigned 64-bit integer).

#### Remarks

- 64-bit counter provides much larger range than GetTickCount()
- Wraps around after approximately 584 million years
- Preferred over GetTickCount() for long-running applications
- Not affected by system time changes

#### Examples

```mql5
// Measure long-running operations
ulong startTime = GetTickCount64();

// Run for hours or days
while(!IsStopped()) {
    // Long-running operation
    ProcessData();

    if(GetTickCount64() - startTime > 3600000) {  // 1 hour
        Print("1 hour has elapsed");
        break;
    }
}

// Uptime tracking
ulong systemUptime = GetTickCount64();
ulong hours = systemUptime / 3600000;
ulong minutes = (systemUptime % 3600000) / 60000;

PrintFormat("System uptime: %llu hours, %llu minutes", hours, minutes);
```

---

### GetMicrosecondCount()

Returns the number of microseconds that have elapsed since the start of the MQL5 program.

#### Syntax

```mql5
ulong GetMicrosecondCount();
```

#### Parameters

None.

#### Return Value

Number of microseconds since program start as `ulong` (unsigned 64-bit integer).

#### Remarks

- Provides microsecond-level precision (higher than GetTickCount)
- Counter is specific to the MQL5 program instance
- Resets when the program is restarted
- Ideal for high-precision timing measurements

#### Examples

```mql5
// High-precision timing
ulong startTime = GetMicrosecondCount();

// Critical operation to measure
ExecuteCriticalOperation();

ulong elapsed = GetMicrosecondCount() - startTime;
PrintFormat("Operation took %llu microseconds (%.6f seconds)", elapsed, elapsed / 1000000.0);

// Benchmarking
ulong total = 0;
int iterations = 1000;

for(int i = 0; i < iterations; i++) {
    ulong start = GetMicrosecondCount();
    FunctionToBenchmark();
    total += GetMicrosecondCount() - start;
}

Print("Average execution time: ", total / iterations, " microseconds");

// Detecting timeouts
ulong timeout = 5000000;  // 5 seconds in microseconds
ulong start = GetMicrosecondCount();

while(!OperationComplete()) {
    if(GetMicrosecondCount() - start > timeout) {
        Print("Operation timed out!");
        break;
    }
    Sleep(10);
}
```

---

### PeriodSeconds()

Returns the number of seconds in the specified chart timeframe period.

#### Syntax

```mql5
int PeriodSeconds(
    ENUM_TIMEFRAMES period=PERIOD_CURRENT     // Chart timeframe
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `period` | ENUM_TIMEFRAMES | Chart timeframe (PERIOD_CURRENT = current chart timeframe) |

#### Return Value

Number of seconds in the specified period as `int`.

#### Remarks

- Returns 60 for M1, 300 for M5, 900 for M15, etc.
- Returns 0 for PERIOD_CURRENT if called outside a chart context
- Useful for time-based calculations independent of timeframe

#### Timeframe Values

| Timeframe | Constant | Seconds |
|-----------|----------|---------|
| M1 | PERIOD_M1 | 60 |
| M5 | PERIOD_M5 | 300 |
| M15 | PERIOD_M15 | 900 |
| M30 | PERIOD_M30 | 1800 |
| H1 | PERIOD_H1 | 3600 |
| H4 | PERIOD_H4 | 14400 |
| D1 | PERIOD_D1 | 86400 |
| W1 | PERIOD_W1 | 604800 |
| MN1 | PERIOD_MN1 | 2592000 |

#### Examples

```mql5
// Get current period in seconds
int periodSeconds = PeriodSeconds();
Print("Current period: ", periodSeconds, " seconds");

// Get specific period
int h1Seconds = PeriodSeconds(PERIOD_H1);
Print("H1 period: ", h1Seconds, " seconds");

// Calculate periods remaining in day
int periodsInDay = 86400 / PeriodSeconds();
Print("Periods in current day: ", periodsInDay);

// Convert time to period-based count
datetime startTime = StringToTime("2023-01-01 00:00");
datetime currentTime = TimeCurrent();
int elapsedPeriods = (int)((currentTime - startTime) / PeriodSeconds());
Print("Elapsed periods: ", elapsedPeriods);

// Timeframe-independent calculations
void OnTick() {
    static datetime lastBarTime = 0;
    datetime currentBarTime = Time[0];

    int periodSec = PeriodSeconds();

    // Check if new bar (works on any timeframe)
    if(currentBarTime != lastBarTime) {
        Print("New bar detected. Period: ", periodSec, " seconds");
        lastBarTime = currentBarTime;
    }
}
```

---

## Program Control Functions

### ExpertRemove()

Stops the Expert Advisor and unloads it from the chart.

#### Syntax

```mql5
void ExpertRemove();
```

#### Parameters

None.

#### Return Value

None (void).

#### Remarks

- Unloads the EA from the chart
- OnDeinit() event handler is called with reason REASON_REMOVE
- Function does not terminate execution immediately
- EA continues until current handler (OnTick, OnTimer, etc.) completes
- Use when you want to programmatically remove an EA

#### Examples

```mql5
// Remove EA after specific condition
void OnTick() {
    if(AccountInfoDouble(ACCOUNT_PROFIT) < -1000) {
        Print("Maximum drawdown reached. Removing EA...");
        ExpertRemove();
        return;
    }

    // Continue normal operation
    // ...
}

// Remove EA after certain time
input datetime expirationTime = D'2023.12.31 23:59';

void OnTick() {
    if(TimeCurrent() > expirationTime) {
        Print("EA has expired. Removing...");
        ExpertRemove();
        return;
    }
}

// Remove EA after completing task
input int maxTrades = 10;
int tradeCount = 0;

void OnTick() {
    if(tradeCount >= maxTrades) {
        Print("Completed ", maxTrades, " trades. Removing EA.");
        ExpertRemove();
        return;
    }

    if(OpenTrade()) {
        tradeCount++;
    }
}

// Combine with cleanup in OnDeinit()
void OnDeinit(const int reason) {
    if(reason == REASON_REMOVE) {
        Print("EA removed by ExpertRemove() call");
        // Perform cleanup
        CloseAllPositions();
        SaveStateToFile();
    }
}
```

---

### TerminalClose()

Commands the MetaTrader 5 terminal to complete operation (close the application).

#### Syntax

```mql5
void TerminalClose();
```

#### Parameters

None.

#### Return Value

None (void).

#### Remarks

- Attempts to close the entire terminal application
- User may be prompted to save data
- Does NOT force immediate closure
- Use with caution - should only be used in specific scenarios
- Works in scripts and Expert Advisors

#### Examples

```mql5
// Close terminal after operation completes
void OnStart() {
    PerformCriticalOperation();

    if(OperationSuccessful()) {
        Print("Operation completed successfully. Closing terminal...");
        TerminalClose();
    }
}

// Close terminal at specific time
input datetime closeTime = D'2023.12.31 23:59:59';

void OnTick() {
    if(TimeCurrent() >= closeTime) {
        Print("Closing terminal at scheduled time...");
        TerminalClose();
    }
}

// Emergency shutdown
void EmergencyShutdown() {
    Print("EMERGENCY SHUTDOWN INITIATED");

    // Save critical data
    SaveAllData();

    // Close all positions
    CloseAllPositions();

    // Close terminal
    TerminalClose();
}
```

---

### DebugBreak()

Creates a program breakpoint for debugging purposes.

#### Syntax

```mql5
void DebugBreak();
```

#### Parameters

None.

#### Return Value

None (void).

#### Remarks

- Only works when debugging in MetaEditor
- Pauses program execution at the breakpoint
- Allows inspection of variables and state
- Has no effect when program runs normally (not in debug mode)
- Useful for conditional breakpoints

#### Examples

```mql5
// Conditional breakpoint
void OnTick() {
    double profit = CalculateProfit();

    // Break only when profit exceeds threshold
    if(profit > 10000) {
        DebugBreak();  // Execution pauses here in debug mode
        Print("High profit detected: ", profit);
    }
}

// Debug complex loop
void ProcessArray(double &arr[], int size) {
    for(int i = 0; i < size; i++) {
        arr[i] = ComplexCalculation(i);

        // Break when specific index is reached
        if(i == 500) {
            DebugBreak();  // Inspect state at iteration 500
        }
    }
}

// Debug error condition
bool OpenPosition() {
    if(!ValidateTrade()) {
        Print("Trade validation failed");
        DebugBreak();  // Examine validation failure
        return false;
    }

    // Continue with trade
    // ...
}

// Note: DebugBreak() has no effect in production (non-debug mode)
```

---

## Notification Functions

### SendNotification()

Sends push notifications to mobile terminals (MetaTrader 5 Android/iOS) with configured MetaQuotes ID.

#### Syntax

```mql5
bool SendNotification(
    const string text     // Notification text
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `text` | string | Notification text (maximum 255 characters) |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- **Rate Limits**:
  - Maximum 2 calls per second
  - Maximum 10 calls per minute
- MetaQuotes ID must be configured in terminal Settings > Notifications
- Works on mobile devices with MetaTrader 5 app installed
- Notifications are sent even if terminal is minimized
- Check GetLastError() for failure reason

#### Setup Requirements

1. Open MetaTrader 5 terminal
2. Go to Tools > Options > Notifications tab
3. Enable "Enable Push Notifications"
4. Enter your MetaQuotes ID (get from MT5 mobile app)
5. Test with "Send Test Message" button

#### Examples

```mql5
// Send trade notification
void OnTrade() {
    if(PositionsTotal() > 0) {
        string msg = StringFormat("Position opened: %s %s",
                                  EnumToString(PositionGetInteger(POSITION_TYPE)),
                                  PositionGetString(POSITION_SYMBOL));
        SendNotification(msg);
    }
}

// Send alert notification
void OnTick() {
    static double lastAlertPrice = 0;
    double currentPrice = SymbolInfoDouble(Symbol(), SYMBOL_BID);

    if(currentPrice > 1.1000 && lastAlertPrice <= 1.1000) {
        SendNotification(StringFormat("Alert: %s crossed 1.1000", Symbol()));
        lastAlertPrice = currentPrice;
    }
}

// Error notification
if(!OrderOpen(...)) {
    int error = GetLastError();
    string msg = StringFormat("Order failed: Error %d", error);
    SendNotification(msg);
}

// Combined with rate limiting
class NotificationManager {
private:
    datetime lastNotificationTime;
    int notificationCount;
    int notificationCountMinute;

public:
    bool SafeSend(string message) {
        datetime currentTime = TimeCurrent();

        // Reset counters if new minute
        if(currentTime - lastNotificationTime > 60) {
            notificationCountMinute = 0;
        }

        // Check rate limits
        if(notificationCountMinute >= 10) {
            Print("Notification rate limit exceeded (10/minute)");
            return false;
        }

        if(currentTime - lastNotificationTime < 1 && notificationCount > 0) {
            Print("Notification rate limit exceeded (2/second)");
            return false;
        }

        // Send notification
        if(SendNotification(message)) {
            lastNotificationTime = currentTime;
            notificationCount++;
            notificationCountMinute++;
            return true;
        }

        return false;
    }
};
```

---

### PlaySound()

Plays a sound file in WAV format.

#### Syntax

```mql5
bool PlaySound(
    const string filename     // Sound file path
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `filename` | string | Sound file path or NULL to stop playback |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- Only WAV format files are supported
- File search order:
  1. Terminal folder `MQL5\Files`
  2. If not found, searches in `Sounds` folder
- Pass `NULL` or empty string to stop playback
- Only one sound can play at a time
- Asynchronous - does not block execution
- Use PlaySound() with same file to restart playback

#### Sound File Locations

- **Custom sounds**: `<Terminal_Data>\MQL5\Files\`
- **Built-in sounds**: `<Terminal_Data>\Sounds\`

Common built-in sounds:
- `alert.wav`
- `alert2.wav`
- `connect.wav`
- `disconnect.wav`
- `ok.wav`
- `timeout.wav`
- `tick.wav`
- `news.wav`

#### Examples

```mql5
// Play built-in alert sound
PlaySound("alert.wav");

// Play custom sound from Files folder
PlaySound("my_custom_sound.wav");

// Stop playback
PlaySound(NULL);
PlaySound("");

// Play sound on trade
void OnTrade() {
    if(PositionsTotal() > 0) {
        PlaySound("ok.wav");  // Success sound
    }
}

// Alert on condition
void OnTick() {
    double rsi = GetRSIValue();

    if(rsi > 70) {
        PlaySound("alert.wav");  // Overbought alert
        Comment("RSI Overbought: ", rsi);
    } else if(rsi < 30) {
        PlaySound("alert2.wav");  // Oversold alert
        Comment("RSI Oversold: ", rsi);
    }
}

// Sound notifications manager
class SoundManager {
private:
    string alertSound;
    string successSound;
    string errorSound;

public:
    SoundManager(string alert = "alert.wav",
                 string success = "ok.wav",
                 string error = "timeout.wav") {
        alertSound = alert;
        successSound = success;
        errorSound = error;
    }

    void Alert() { PlaySound(alertSound); }
    void Success() { PlaySound(successSound); }
    void Error() { PlaySound(errorSound); }
    void Stop() { PlaySound(NULL); }
};

// Usage
SoundManager* soundManager;

int OnInit() {
    soundManager = new SoundManager("custom_alert.wav", "success.wav", "error.wav");
    return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason) {
    delete soundManager;
}

void OnTick() {
    if(TradeCondition()) {
        if(OpenTrade()) {
            soundManager.Success();
        } else {
            soundManager.Error();
        }
    }
}
```

---

## Error Handling Functions

### ResetLastError()

Sets the value of the predefined variable `_LastError` to zero.

#### Syntax

```mql5
void ResetLastError();
```

#### Parameters

None.

#### Return Value

None (void).

#### Remarks

- Clears the last error code
- Should be called before a function that might fail
- Then call GetLastError() after to check for new errors
- Essential pattern for proper error handling

#### Examples

```mql5
// Standard error handling pattern
ResetLastError();

if(!OrderOpen(...)) {
    int error = GetLastError();
    Print("Order open failed. Error code: ", error, " - ", ErrorDescription(error));
    return;
}

// Checking specific errors
ResetLastError();
double value = SymbolInfoDouble(Symbol(), SYMBOL_BID);
if(GetLastError() != 0) {
    Print("Error getting symbol info");
    return;
}

// Error handling in loop
for(int i = 0; i < OrdersTotal(); i++) {
    ResetLastError();

    if(!SelectOrder(i)) {
        Print("Failed to select order ", i, ". Error: ", GetLastError());
        continue;
    }

    // Process order
    ProcessOrder();
}

// Function with error handling
bool MyFunction() {
    ResetLastError();

    // Attempt operation
    if(!RiskyOperation()) {
        Print("Operation failed. Error: ", GetLastError());
        return false;
    }

    return true;
}

// Combining with GetLastError()
void SafeFunctionCall() {
    ResetLastError();

    bool result = SomeFunction();

    int error = GetLastError();

    if(error != 0 || !result) {
        Print("Error occurred: ", error);
        // Handle error
    } else {
        Print("Success");
    }
}
```

---

### SetUserError()

Sets the predefined variable `_LastError` to a user-defined error code.

#### Syntax

```mql5
void SetUserError(
    int user_error     // User error number (0-65535)
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `user_error` | int | User error code (0-65535) |

#### Return Value

None (void).

#### Remarks

- Sets error to `ERR_USER_ERROR_FIRST + user_error`
- Allows custom error codes beyond built-in errors
- `ERR_USER_ERROR_FIRST` = 65536
- User error range: 65536 to 131071
- Useful for custom validation and error handling

#### Examples

```mql5
// Define custom error codes
enum UserErrors {
    ERR_CUSTOM_INVALID_INPUT = 1,
    ERR_CUSTOM_CONDITION_FAILED = 2,
    ERR_CUSTOM_FILE_NOT_FOUND = 3,
    ERR_CUSTOM_TIMEOUT = 4
};

// Validate input function
bool ValidateInput(double value) {
    if(value <= 0) {
        SetUserError(ERR_CUSTOM_INVALID_INPUT);
        return false;
    }
    return true;
}

// Usage
void OnTick() {
    ResetLastError();

    double lotSize = InputLotSize;

    if(!ValidateInput(lotSize)) {
        int error = GetLastError();
        if(error >= ERR_USER_ERROR_FIRST) {
            Print("Custom error: ", error - ERR_USER_ERROR_FIRST);
        } else {
            Print("System error: ", error);
        }
        return;
    }

    // Continue with valid input
}

// Advanced error handling
enum {
    ERR_VALIDATION_FAILED = 100,
    ERR_RISK_LIMIT_EXCEEDED = 101,
    ERR_ACCOUNT_MISMATCH = 102
};

bool ValidateTrade() {
    if(AccountInfoInteger(ACCOUNT_LOGIN) != ExpectedAccount) {
        SetUserError(ERR_ACCOUNT_MISMATCH);
        return false;
    }

    if(CalculateRisk() > MaxRisk) {
        SetUserError(ERR_RISK_LIMIT_EXCEEDED);
        return false;
    }

    return true;
}

void ExecuteTrade() {
    ResetLastError();

    if(!ValidateTrade()) {
        int error = GetLastError();
        if(error == ERR_USER_ERROR_FIRST + ERR_ACCOUNT_MISMATCH) {
            Print("Error: Wrong account!");
        } else if(error == ERR_USER_ERROR_FIRST + ERR_RISK_LIMIT_EXCEEDED) {
            Print("Error: Risk limit exceeded!");
        }
        return;
    }

    // Trade is valid, execute
    OpenTrade();
}
```

---

### SetReturnError()

Sets the code that the terminal process returns when completing operation.

#### Syntax

```mql5
void SetReturnError(
    int error_code     // Error code to return
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `error_code` | int | Error code to return |

#### Return Value

None (void).

#### Remarks

- Used primarily in scripts and testing scenarios
- Sets the exit code for the terminal process
- Advanced function - rarely used in typical EAs
- Can be used for automation and batch processing

#### Examples

```mql5
// Script that sets exit code
void OnStart() {
    if(!PerformCriticalOperation()) {
        SetReturnError(1);  // Exit with error code 1
        return;
    }

    SetReturnError(0);  // Success
}

// Automated testing script
void OnStart() {
    int passedTests = 0;
    int totalTests = 10;

    for(int i = 0; i < totalTests; i++) {
        if(RunTest(i)) {
            passedTests++;
        }
    }

    if(passedTests == totalTests) {
        SetReturnError(0);  // All tests passed
    } else {
        SetReturnError(totalTests - passedTests);  // Number of failed tests
    }
}

// Error code mapping
enum ExitCodes {
    EXIT_SUCCESS = 0,
    EXIT_GENERAL_ERROR = 1,
    EXIT_VALIDATION_ERROR = 2,
    EXIT_NETWORK_ERROR = 3,
    EXIT_DATA_ERROR = 4
};

void ProcessData() {
    if(!ValidateData()) {
        SetReturnError(EXIT_VALIDATION_ERROR);
        return;
    }

    if(!DownloadData()) {
        SetReturnError(EXIT_NETWORK_ERROR);
        return;
    }

    if(!ParseData()) {
        SetReturnError(EXIT_DATA_ERROR);
        return;
    }

    SetReturnError(EXIT_SUCCESS);
}
```

---

## Memory Management

### ZeroMemory()

Resets a variable passed by reference to zero/empty. The variable can be of any type except classes and structures with constructors.

#### Syntax

```mql5
void ZeroMemory(
    void& variable     // Variable to reset
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `variable` | void& | Reference to variable to be reset |

#### Return Value

None (void).

#### Remarks

- Sets all bytes of the variable to zero
- Works with simple types, structures (without constructors), arrays
- Does NOT work with:
  - Classes (have constructors)
  - Structures with constructors
  - Strings (StringClear() should be used instead)
- Useful for clearing buffers and resetting state

#### Examples

```mql5
// Clear structure
struct TradeInfo {
    double price;
    double lot;
    int ticket;
    datetime time;
};

TradeInfo trade;
ZeroMemory(trade);
// Now all fields are 0

// Clear array
double buffer[100];
ZeroMemory(buffer);
// All elements now 0.0

// Reset state in structure
struct EAState {
    int tradesOpened;
    int tradesClosed;
    double totalProfit;
    bool isEnabled;
};

EAState state;
state.tradesOpened = 10;
state.totalProfit = 500.0;

// Later, reset state
ZeroMemory(state);
// All fields back to zero/false

// Clear buffer before use
uchar dataBuffer[1024];
ZeroMemory(dataBuffer);

// Fill buffer
for(int i = 0; i < 1024; i++) {
    dataBuffer[i] = GenerateByte();
}

// Reuse buffer
ZeroMemory(dataBuffer);

// Note: Cannot use with classes
class MyClass {
    int value;
public:
    MyClass() { value = 10; }
};

MyClass obj;
// ZeroMemory(obj);  // ERROR: Cannot use with class!

// Use with MqlTradeRequest
MqlTradeRequest request;
ZeroMemory(request);
request.action = TRADE_ACTION_DEAL;
request.symbol = Symbol();
request.volume = 0.1;
// ... other fields
```

---

### CheckPointer()

Returns the type of the object pointer.

#### Syntax

```mql5
int CheckPointer(
    object* pointer     // Pointer to check
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `pointer` | object* | Pointer to object |

#### Return Value

Returns one of the following:

| Value | Constant | Description |
|-------|----------|-------------|
| 0 | POINTER_INVALID | Invalid pointer |
| 1 | POINTER_DYNAMIC | Dynamically created object (new) |
| 2 | POINTER_AUTOMATIC | Automatically created object |

#### Remarks

- Used to check pointer validity and type
- Essential for safe memory management
- Prevents access to invalid pointers
- Distinguish between stack and heap objects

#### Examples

```mql5
// Check pointer before use
class MyClass {
    int value;
};

MyClass* obj = new MyClass();

if(CheckPointer(obj) == POINTER_INVALID) {
    Print("Invalid pointer!");
} else {
    Print("Valid pointer");
    delete obj;
}

// Safe pointer usage
MyClass* ptr = GetObjectPointer();

if(ptr != NULL && CheckPointer(ptr) != POINTER_INVALID) {
    ptr.value = 100;
} else {
    Print("Pointer is invalid");
}

// Check if dynamically allocated
MyClass* obj = new MyClass();

int ptrType = CheckPointer(obj);

if(ptrType == POINTER_DYNAMIC) {
    Print("Dynamically allocated - must delete");
    delete obj;
} else if(ptrType == POINTER_AUTOMATIC) {
    Print("Automatic object - no need to delete");
} else {
    Print("Invalid pointer");
}

// Array of pointers checking
MyClass* arr[10];
for(int i = 0; i < 10; i++) {
    arr[i] = new MyClass();
}

// Cleanup
for(int i = 0; i < 10; i++) {
    if(CheckPointer(arr[i]) == POINTER_DYNAMIC) {
        delete arr[i];
        arr[i] = NULL;
    }
}

// Function returning pointer
MyClass* CreateObject() {
    return new MyClass();
}

MyClass* obj = CreateObject();

// Verify object creation
if(CheckPointer(obj) != POINTER_DYNAMIC) {
    Print("Failed to create object");
    return;
}

// Use object safely
// ...

// Clean up
delete obj;
```

---

### GetPointer()

Returns the object pointer.

#### Syntax

```mql5
template<typename T>
T* GetPointer(
    T& object     // Object reference
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `object` | T& | Reference to object |

#### Return Value

Pointer to the object.

#### Remarks

- Returns pointer to an object
- Useful for passing objects by pointer
- Can be used for polymorphism
- Allows manipulation of objects through pointers

#### Examples

```mql5
// Get pointer from object
class MyClass {
    int value;
};

MyClass obj;
MyClass* ptr = GetPointer(obj);

ptr.value = 100;
Print("obj.value = ", obj.value);  // 100

// Pass to function expecting pointer
void ProcessObject(MyClass* objPtr) {
    objPtr.value = 200;
}

MyClass obj2;
ProcessObject(GetPointer(obj2));

// Array of pointers to objects
MyClass objectsArray[5];
MyClass* pointersArray[5];

for(int i = 0; i < 5; i++) {
    pointersArray[i] = GetPointer(objectsArray[i]);
}

// Now use pointers
for(int i = 0; i < 5; i++) {
    pointersArray[i].value = i * 10;
}

// Polymorphism
class Base {
    virtual void Action() { Print("Base action"); }
};

class Derived : public Base {
    void Action() override { Print("Derived action"); }
};

Derived derivedObj;
Base* basePtr = GetPointer(derivedObj);
basePtr.Action();  // "Derived action"

// Returning pointer from function
class Container {
    MyClass internalObj;

    MyClass* GetInternalObject() {
        return GetPointer(internalObj);
    }
};

Container container;
MyClass* ptr = container.GetInternalObject();
// ptr points to container.internalObj
```

---

## Cryptographic Functions

### CryptEncode()

Transforms data from an array using the specified cryptographic method (encryption, hashing, encoding).

#### Syntax

```mql5
uint CryptEncode(
    ENUM_CRYPT_METHOD method,      // Cryptographic method
    const uchar& data[],            // Source data
    const uchar& key[],             // Key (if required)
    uchar& result[]                 // Result buffer
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `method` | ENUM_CRYPT_METHOD | Cryptographic method (hash, encryption, encoding) |
| `data` | uchar& | Source data array |
| `key` | uchar& | Key data (required for some methods) |
| `result` | uchar& | Result buffer (receives output) |

#### Cryptographic Methods

| Method | Description |
|--------|-------------|
| `CRYPT_HASH1` | MD5 hash |
| `CRYPT_HASH2` | SHA-1 hash |
| `CRYPT_HASH3` | SHA-256 hash |
| `CRYPT_BASE64` | Base64 encoding |
| `CRYPT_AES128` | AES-128 encryption |
| `CRYPT_AES192` | AES-192 encryption |
| `CRYPT_AES256` | AES-256 encryption |
| `CRYPT_DES` | DES encryption |

#### Return Value

Returns the size of the result data in bytes, or 0 on error.

#### Remarks

- Used for encryption, hashing, and encoding
- Key parameter is optional for some methods (hashing, encoding)
- Result array is automatically resized

#### Examples

```mql5
// MD5 Hash
string text = "Hello World";
uchar data[], result[];
StringToCharArray(text, data);

uint size = CryptEncode(CRYPT_HASH1, data, data, result);

Print("MD5 Hash: ", ArrayToHexString(result));

// SHA-256 Hash
uchar data[], result[];
StringToCharArray("Secret Password", data);

CryptEncode(CRYPT_HASH3, data, data, result);
Print("SHA-256: ", ArrayToHexString(result));

// Base64 Encoding
string original = "Hello MQL5!";
uchar src[], dst[];
StringToCharArray(original, src);

CryptEncode(CRYPT_BASE64, src, src, dst);
string encoded = CharArrayToString(dst);
Print("Base64: ", encoded);

// AES-256 Encryption
uchar plaintext[], key[], iv[], ciphertext[];

// Prepare data
StringToCharArray("Secret message", plaintext);
StringToCharArray("my-secret-key-32-bytes-long!!", key);

// Encrypt
CryptEncode(CRYPT_AES256, plaintext, key, ciphertext);

// Print encrypted data (hex)
Print("Encrypted: ", ArrayToHexString(ciphertext));

// Helper function for hex display
string ArrayToHexString(const uchar& arr[]) {
    string result = "";
    for(int i = 0; i < ArraySize(arr); i++) {
        result += StringFormat("%02X", arr[i]);
    }
    return result;
}
```

---

### CryptDecode()

Performs the inverse transformation of data from an array (decryption, decoding).

#### Syntax

```mql5
uint CryptDecode(
    ENUM_CRYPT_METHOD method,      // Cryptographic method
    const uchar& data[],            // Encoded/encrypted data
    const uchar& key[],             // Key (if required)
    uchar& result[]                 // Result buffer
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `method` | ENUM_CRYPT_METHOD | Cryptographic method |
| `data` | uchar& | Encoded/encrypted data |
| `key` | uchar& | Key data (required for decryption) |
| `result` | uchar& | Result buffer (receives output) |

#### Return Value

Returns the size of the result data in bytes, or 0 on error.

#### Remarks

- Used for decryption and decoding
- Must use the same key as used for encryption
- Opposite of CryptEncode()

#### Examples

```mql5
// Base64 Decoding
string encoded = "SGVsbG8gTVFMNQ==";
uchar src[], dst[];
StringToCharArray(encoded, src);

CryptDecode(CRYPT_BASE64, src, src, dst);
string decoded = CharArrayToString(dst);
Print("Decoded: ", decoded);  // "Hello MQL5!"

// AES-256 Decryption
uchar key[], ciphertext[], decrypted[];

// Key must match encryption key
StringToCharArray("my-secret-key-32-bytes-long!!", key);

// Ciphertext from encryption
// (Assume ciphertext contains encrypted data)

// Decrypt
CryptDecode(CRYPT_AES256, ciphertext, key, decrypted);

// Convert to string
string message = CharArrayToString(decrypted);
Print("Decrypted message: ", message);

// Complete encryption/decryption example
void EncryptDecryptExample() {
    string originalText = "Secret Message";

    // Prepare data
    uchar plaintext[], key[], ciphertext[], decrypted[];
    StringToCharArray(originalText, plaintext);
    StringToCharArray("my-32-byte-secret-key........", key);

    // Encrypt
    CryptEncode(CRYPT_AES256, plaintext, key, ciphertext);
    Print("Encrypted (hex): ", ArrayToHexString(ciphertext));

    // Decrypt
    CryptDecode(CRYPT_AES256, ciphertext, key, decrypted);

    // Verify
    string decryptedText = CharArrayToString(decrypted);
    Print("Decrypted: ", decryptedText);

    if(originalText == decryptedText) {
        Print("Encryption/Decryption successful!");
    }
}
```

---

## Resource Functions

### ResourceCreate()

Creates an image resource based on a data set.

#### Syntax

```mql5
bool ResourceCreate(
    const string resource_name,      // Resource name
    const uchar& data[],             // Image data
    uint width,                      // Image width
    uint height,                     // Image height
    uint color_depth,                // Color depth (bits per pixel)
    uint data_offset=0               // Data offset
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `resource_name` | string | Resource name (::Name format) |
| `data` | uchar& | Image data array |
| `width` | uint | Image width in pixels |
| `height` | uint | Image height in pixels |
| `color_depth` | uint | Color depth (usually 32 for RGBA) |
| `data_offset` | uint | Offset in data array (default: 0) |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- Creates a graphical resource from raw data
- Used for dynamic image creation
- Resource name must start with "::"
- Resources can be used in ObjectSetString() with OBJPROP_BMPFILE

#### Examples

```mql5
// Create simple colored rectangle
uchar data[];
uint width = 100;
uint height = 100;
ArrayResize(data, width * height * 4);  // RGBA

// Fill with red color
for(int i = 0; i < width * height; i++) {
    data[i * 4 + 0] = 255;  // R
    data[i * 4 + 1] = 0;    // G
    data[i * 4 + 2] = 0;    // B
    data[i * 4 + 3] = 255;  // A (alpha)
}

ResourceCreate("::MyRedRectangle", data, width, height, 32);

// Use in chart object
ObjectCreate(0, "rect", OBJ_BITMAP_LABEL, 0, 0, 0);
ObjectSetInteger(0, "rect", OBJPROP_XDISTANCE, 10);
ObjectSetInteger(0, "rect", OBJPROP_YDISTANCE, 10);
ObjectSetString(0, "rect", OBJPROP_BMPFILE, 0, "::MyRedRectangle");

// Create gradient
void CreateGradientResource() {
    uint width = 200;
    uint height = 100;
    uchar data[];
    ArrayResize(data, width * height * 4);

    for(uint y = 0; y < height; y++) {
        for(uint x = 0; x < width; x++) {
            uint idx = (y * width + x) * 4;

            // Blue to red gradient
            data[idx + 0] = (uchar)(x * 255 / width);     // R
            data[idx + 1] = (uchar)(y * 255 / height);    // G
            data[idx + 2] = 255 - (uchar)(x * 255 / width); // B
            data[idx + 3] = 255;                          // A
        }
    }

    ResourceCreate("::Gradient", data, width, height, 32);
}
```

---

### ResourceFree()

Deletes a dynamically created resource, freeing the memory allocated for it.

#### Syntax

```mql5
bool ResourceFree(
    const string resource_name     // Resource name
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `resource_name` | string | Resource name (::Name format) |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- Frees memory used by dynamically created resources
- Should be called when resource is no longer needed
- Important for memory management in long-running programs

#### Examples

```mql5
// Create resource
ResourceCreate("::MyResource", data, width, height, 32);

// Use resource...

// Free resource when done
ResourceFree("::MyResource");

// In OnDeinit
void OnDeinit(const int reason) {
    // Clean up all created resources
    ResourceFree("::Resource1");
    ResourceFree("::Resource2");
    ResourceFree("::Resource3");
}

// Safe resource creation with cleanup
class ResourceManager {
private:
    string resourceName;

public:
    ResourceManager(string name) : resourceName(name) {}

    bool Create(uchar& data[], uint w, uint h, uint depth) {
        return ResourceCreate(resourceName, data, w, h, depth);
    }

    ~ResourceManager() {
        ResourceFree(resourceName);
    }
};

// Usage
ResourceManager* manager = new ResourceManager("::MyResource");
manager.Create(data, 100, 100, 32);

// Automatic cleanup on delete
delete manager;
```

---

### ResourceReadImage()

Reads data from a graphical resource created by ResourceCreate() or saved in EX5 file during compilation.

#### Syntax

```mql5
bool ResourceReadImage(
    const string resource_name,     // Resource name
    uchar& data[],                  // Image data buffer
    uint& width[],                  // Image width (output)
    uint& height[]                  // Image height (output)
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `resource_name` | string | Resource name (::Name format) |
| `data` | uchar& | Buffer to receive image data |
| `width` | uint& | Array to receive image width |
| `height` | uint& | Array to receive image height |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- Reads image data from a resource
- Useful for image manipulation
- Can read resources embedded in EX5 file

#### Examples

```mql5
// Read resource properties
uchar data[];
uint width[], height[];

if(ResourceReadImage("::MyResource", data, width, height)) {
    Print("Resource dimensions: ", width[0], " x ", height[0]);
    Print("Data size: ", ArraySize(data), " bytes");
}

// Modify resource
void ModifyResource() {
    uchar data[];
    uint w[], h[];

    // Read current resource
    ResourceReadImage("::Original", data, w, h);

    // Modify data (e.g., apply filter)
    for(int i = 0; i < ArraySize(data); i += 4) {
        data[i] = 255 - data[i];  // Invert red channel
    }

    // Create new resource
    ResourceCreate("::Modified", data, w[0], h[0], 32);
}

// Analyze resource
void AnalyzeResource(string name) {
    uchar data[];
    uint w[], h[];

    if(!ResourceReadImage(name, data, w, h)) {
        Print("Failed to read resource");
        return;
    }

    Print("Resource: ", name);
    Print("Dimensions: ", w[0], "x", h[0]);
    Print("Pixel count: ", w[0] * h[0]);
    Print("Data size: ", ArraySize(data), " bytes");

    // Check format
    uint expectedSize = w[0] * h[0] * 4;  // RGBA
    if(ArraySize(data) == expectedSize) {
        Print("Format: RGBA 32-bit");
    }
}
```

---

### ResourceSave()

Saves a resource to a specified file.

#### Syntax

```mql5
bool ResourceSave(
    const string resource_name,     // Resource name
    const string file_name          // Output file name
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `resource_name` | string | Resource name (::Name format) |
| `file_name` | string | Output file path (relative to MQL5\Files) |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- Saves graphical resource to file
- Output path is relative to MQL5\Files folder
- Useful for exporting dynamically created images
- Files can be accessed via FileOpen()

#### Examples

```mql5
// Create and save resource
ResourceCreate("::MyResource", data, width, height, 32);

// Save to file
ResourceSave("::MyResource", "images/output.png");

// Save screenshot of resource
void SaveResourceScreenshot(string resourceName) {
    string filename = "screenshots/resource_" + IntegerToString(GetTickCount()) + ".png";

    if(ResourceSave(resourceName, filename)) {
        Print("Resource saved to: ", filename);
    } else {
        Print("Failed to save resource");
    }
}

// Export resources
void ExportAllResources() {
    string resources[] = {"::Resource1", "::Resource2", "::Resource3"};

    for(int i = 0; i < ArraySize(resources); i++) {
        string filename = "exports/resource_" + IntegerToString(i) + ".png";

        if(ResourceSave(resources[i], filename)) {
            Print("Exported: ", resources[i]);
        } else {
            Print("Failed to export: ", resources[i]);
        }
    }
}

// Create timestamped backup
void BackupResource(string resourceName) {
    datetime now = TimeCurrent();
    string timestamp = TimeToString(now, TIME_DATE|TIME_SECONDS);
    StringReplace(timestamp, " ", "_");
    StringReplace(timestamp, ":", "-");

    string filename = "backups/" + resourceName + "_" + timestamp + ".png";

    ResourceSave(resourceName, filename);
    Print("Backup created: ", filename);
}
```

---

## Tester Functions

### TesterStop()

Gives the program operation completion command when testing in Strategy Tester.

#### Syntax

```mql5
void TesterStop();
```

#### Parameters

None.

#### Return Value

None (void).

#### Remarks

- Only works during Strategy Tester backtesting
- Stops the test prematurely
- OnTester() handler is called after TesterStop()
- Useful for stopping test after certain condition is met

#### Examples

```mql5
// Stop test after target profit reached
double OnTester() {
    double profit = TesterStatistics(STAT_PROFIT);

    if(profit >= 1000) {
        Print("Target profit reached. Stopping test.");
        TesterStop();
    }

    return(profit);
}

// Stop test after maximum drawdown
void OnTick() {
    static double maxEquity = 0;
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);

    if(currentEquity > maxEquity) {
        maxEquity = currentEquity;
    }

    double drawdown = (maxEquity - currentEquity) / maxEquity * 100;

    if(drawdown > 20) {  // 20% drawdown
        Print("Maximum drawdown exceeded. Stopping test.");
        TesterStop();
    }
}

// Stop test after time limit
input datetime maxTestTime = D'2023.12.31';

void OnTick() {
    if(TimeCurrent() > maxTestTime) {
        Print("Test time limit reached. Stopping.");
        TesterStop();
    }
}

// Stop test after N trades
input int maxTrades = 100;

void OnTrade() {
    static int tradeCount = 0;
    tradeCount++;

    if(tradeCount >= maxTrades) {
        Print("Completed ", maxTrades, " trades. Stopping test.");
        TesterStop();
    }
}
```

---

### TesterStatistics()

Returns the value of a specified statistic calculated based on testing results.

#### Syntax

```mql5
double TesterStatistics(
    ENUM_STATISTICS stat_id     // Statistics identifier
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `stat_id` | ENUM_STATISTICS | Statistics identifier |

#### Statistics Identifiers

| Constant | Value | Description |
|----------|-------|-------------|
| `STAT_PROFIT` | 0 | Net profit |
| `STAT_GROSS_PROFIT` | 1 | Gross profit |
| `STAT_GROSS_LOSS` | 2 | Gross loss |
| `STAT_TRADES` | 3 | Total number of trades |
| `STAT_PROFIT_TRADES` | 4 | Number of profitable trades |
| `STAT_LOSS_TRADES` | 5 | Number of losing trades |
| `STAT_SHORT_TRADES` | 6 | Number of short positions |
| `STAT_LONG_TRADES` | 7 | Number of long positions |
| `STAT_PROFIT_FACTOR` | 8 | Profit factor |
| `STAT_RECOVERY_FACTOR` | 9 | Recovery factor |
| `STAT_EXPECTED_PAYOFF` | 10 | Expected payoff |
| `STAT_DEPOSIT_LOAD` | 11 | Deposit load |
| `STAT_EQUITY_DD` | 12 | Maximum equity drawdown (absolute) |
| `STAT_EQUITY_DD_PERCENT` | 13 | Maximum equity drawdown (%) |
| `STAT_MARGIN_DD` | 14 | Maximum margin drawdown (absolute) |
| `STAT_MARGIN_DD_PERCENT` | 15 | Maximum margin drawdown (%) |

#### Return Value

Returns the value of the requested statistic as `double`.

#### Remarks

- Only works in Strategy Tester
- Returns 0 if called outside tester
- Called typically in OnTester() handler
- Essential for custom optimization criteria

#### Examples

```mql5
// Get all statistics in OnTester()
double OnTester() {
    Print("=== Test Results ===");
    Print("Net Profit: ", TesterStatistics(STAT_PROFIT));
    Print("Total Trades: ", TesterStatistics(STAT_TRADES));
    Print("Profit Trades: ", TesterStatistics(STAT_PROFIT_TRADES));
    Print("Loss Trades: ", TesterStatistics(STAT_LOSS_TRADES));
    Print("Profit Factor: ", TesterStatistics(STAT_PROFIT_FACTOR));
    Print("Recovery Factor: ", TesterStatistics(STAT_RECOVERY_FACTOR));
    Print("Expected Payoff: ", TesterStatistics(STAT_EXPECTED_PAYOFF));
    Print("Max Equity DD: ", TesterStatistics(STAT_EQUITY_DD_PERCENT), "%");

    return(TesterStatistics(STAT_PROFIT));
}

// Custom optimization criterion
double OnTester() {
    double profit = TesterStatistics(STAT_PROFIT);
    double profitFactor = TesterStatistics(STAT_PROFIT_FACTOR);
    double maxDD = TesterStatistics(STAT_EQUITY_DD_PERCENT);

    // Custom score: profit * profitFactor / maxDD
    if(maxDD > 0) {
        return(profit * profitFactor / maxDD);
    }

    return(profit);
}

// Filter based on statistics
double OnTester() {
    double profitFactor = TesterStatistics(STAT_PROFIT_FACTOR);
    double maxDD = TesterStatistics(STAT_EQUITY_DD_PERCENT);

    // Penalize if profit factor < 1.5 or drawdown > 20%
    if(profitFactor < 1.5) {
        return(-999999);  // Poor result
    }

    if(maxDD > 20) {
        return(-999999);  // Too risky
    }

    return(TesterStatistics(STAT_PROFIT));
}

// Calculate custom Sharpe ratio
double OnTester() {
    double profit = TesterStatistics(STAT_PROFIT);
    double trades = TesterStatistics(STAT_TRADES);
    double expectedPayoff = TesterStatistics(STAT_EXPECTED_PAYOFF);

    // Simplified Sharpe-like ratio
    if(trades > 10 && expectedPayoff != 0) {
        return(profit / MathSqrt(trades) / MathAbs(expectedPayoff));
    }

    return(0);
}
```

---

### TesterHideIndicators()

Sets the mode of displaying/hiding indicators used in an EA during Strategy Tester visualization.

#### Syntax

```mql5
void TesterHideIndicators(
    bool hide_flag=true     // Hide flag
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `hide_flag` | bool | true = hide indicators, false = show indicators |

#### Return Value

None (void).

#### Remarks

- Only affects visual testing mode
- Hides or shows indicator buffers used by EA
- Does not affect the EA's own indicators
- Useful for cleaner visualization

#### Examples

```mql5
int OnInit() {
    // Hide all auxiliary indicators during visual test
    TesterHideIndicators(true);

    return(INIT_SUCCEEDED);
}

// Toggle indicator visibility
void ToggleIndicators(bool show) {
    TesterHideIndicators(!show);
}

// Show indicators only on specific conditions
void OnTick() {
    static bool showIndicators = false;

    // Show indicators only when position is open
    if(PositionsTotal() > 0 && !showIndicators) {
        TesterHideIndicators(false);
        showIndicators = true;
    } else if(PositionsTotal() == 0 && showIndicators) {
        TesterHideIndicators(true);
        showIndicators = false;
    }
}
```

---

### TesterDeposit()

Emulates depositing funds during a test. Used in money management systems.

#### Syntax

```mql5
bool TesterDeposit(
    double money     // Deposit amount
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `money` | double | Deposit amount |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- Only works in Strategy Tester
- Simulates adding funds to account
- Affects all subsequent calculations
- Useful for testing compounding strategies

#### Examples

```mql5
// Add deposit when profit target reached
void OnTick() {
    static double highestEquity = AccountInfoDouble(ACCOUNT_BALANCE);

    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);

    if(currentEquity > highestEquity * 1.5) {  // 50% growth
        TesterDeposit(currentEquity * 0.5);  // Add 50% of current equity
        highestEquity = currentEquity;
        Print("Deposit added. New balance: ", AccountInfoDouble(ACCOUNT_BALANCE));
    }
}

// Monthly compounding
void OnTick() {
    static int lastMonth = 0;

    MqlDateTime dt;
    TimeCurrent(dt);
    int currentMonth = dt.mon;

    if(currentMonth != lastMonth) {
        // Add 10% of current balance at start of new month
        double deposit = AccountInfoDouble(ACCOUNT_BALANCE) * 0.1;
        TesterDeposit(deposit);

        Print("Monthly deposit added: ", deposit);
        lastMonth = currentMonth;
    }
}

// Fixed schedule deposits
input double depositAmount = 1000;
input int depositIntervalDays = 30;

void OnTick() {
    static datetime lastDepositTime = 0;

    if(lastDepositTime == 0) {
        lastDepositTime = TimeCurrent();
    }

    if(TimeCurrent() - lastDepositTime >= depositIntervalDays * 24 * 3600) {
        TesterDeposit(depositAmount);
        lastDepositTime = TimeCurrent();
        Print("Scheduled deposit: ", depositAmount);
    }
}
```

---

### TesterWithdrawal()

Emulates withdrawing funds during a test.

#### Syntax

```mql5
bool TesterWithdrawal(
    double money     // Withdrawal amount
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `money` | double | Withdrawal amount |

#### Return Value

Returns `true` if successful, `false` otherwise.

#### Remarks

- Only works in Strategy Tester
- Simulates withdrawing funds from account
- Affects all subsequent calculations
- Useful for testing income withdrawal strategies

#### Examples

```mql5
// Withdraw profit when threshold reached
void OnTick() {
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);
    double profit = equity - balance;

    if(profit > 500) {  // Profit exceeds $500
        TesterWithdrawal(500);  // Withdraw $500
        Print("Profit withdrawn: $500");
    }
}

// Regular income withdrawals
input double monthlyWithdrawal = 2000;

void OnTick() {
    static int lastMonth = 0;

    MqlDateTime dt;
    TimeCurrent(dt);
    int currentMonth = dt.mon;

    if(currentMonth != lastMonth) {
        TesterWithdrawal(monthlyWithdrawal);
        Print("Monthly withdrawal: ", monthlyWithdrawal);
        lastMonth = currentMonth;
    }
}

// Percentage-based withdrawal
void OnTick() {
    static double highestEquity = 0;
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);

    if(equity > highestEquity) {
        highestEquity = equity;
    }

    // Withdraw 50% of new profit peaks
    double profit = equity - highestEquity;
    if(profit > 1000) {
        double withdrawal = profit * 0.5;
        TesterWithdrawal(withdrawal);
        Print("Withdrew 50% of peak profit: ", withdrawal);
    }
}

// Combined deposit and withdrawal
void ManageMoney() {
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);

    if(equity > balance * 1.2) {  // 20% profit
        // Withdraw half of profit
        TesterWithdrawal((equity - balance) * 0.5);
    } else if(equity < balance * 0.9) {  // 10% loss
        // Add funds to recover
        TesterDeposit((balance - equity) * 0.5);
    }
}
```

---

## Other Functions

### TranslateKey()

Returns a Unicode character by a virtual key code.

#### Syntax

```mql5
ushort TranslateKey(
    int key_code     // Virtual key code
);
```

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `key_code` | int | Virtual key code |

#### Return Value

Returns the Unicode character as `ushort`.

#### Remarks

- Converts virtual key codes to characters
- Used for keyboard input handling
- Advanced function - rarely used in typical EAs
- Useful for creating keyboard-driven interfaces

#### Examples

```mql5
// Get character for key code
ushort ch = TranslateKey(0x41);  // A key
Print("Character: ", CharToString(ch));

// Convert multiple key codes
void DisplayKeyCodes() {
    int keyCodes[] = {0x41, 0x42, 0x43, 0x44, 0x45};  // A, B, C, D, E

    for(int i = 0; i < ArraySize(keyCodes); i++) {
        ushort ch = TranslateKey(keyCodes[i]);
        Print("Key code ", keyCodes[i], " = ", CharToString(ch));
    }
}

// Keyboard input handler
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
    if(id == CHARTEVENT_KEYDOWN) {
        int keyCode = (int)lparam;
        ushort character = TranslateKey(keyCode);

        Print("Key pressed: ", CharToString(character), " (code: ", keyCode, ")");

        // Handle specific keys
        if(character == 'Q') {
            Print("Q key pressed - Quitting");
            ExpertRemove();
        } else if(character == 'S') {
            Print("S key pressed - Saving state");
            SaveState();
        }
    }
}
```

---

## Practical Examples

### Example 1: Comprehensive Logging System

```mql5
// Advanced logging system with multiple output methods

class Logger {
private:
    bool enableAlert;
    bool enableComment;
    bool enablePrint;
    bool enableFile;
    int logLevel;  // 0=ERROR, 1=WARN, 2=INFO, 3=DEBUG

public:
    Logger(bool alert=true, bool comment=true, bool print=true, bool file=false, int level=2) {
        enableAlert = alert;
        enableComment = comment;
        enablePrint = print;
        enableFile = file;
        logLevel = level;
    }

    void Log(string message, int level=2, string soundFile=NULL) {
        if(level > logLevel) return;

        string timestamp = TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS);
        string levelStr = GetLevelString(level);
        string formattedMessage = "[" + timestamp + "] " + levelStr + ": " + message;

        if(enableAlert) Alert(formattedMessage);
        if(enableComment) Comment(formattedMessage);
        if(enablePrint) Print(formattedMessage);

        if(soundFile != NULL) PlaySound(soundFile);

        if(enableFile) {
            // Write to file
            int handle = FileOpen("log.txt", FILE_WRITE|FILE_READ|FILE_TXT|FILE_ANSI);
            if(handle != INVALID_HANDLE) {
                FileSeek(handle, 0, SEEK_END);
                FileWriteString(handle, formattedMessage + "\r\n");
                FileClose(handle);
            }
        }
    }

    void Error(string message) {
        Log(message, 0, "error.wav");
    }

    void Warning(string message) {
        Log(message, 1, "alert.wav");
    }

    void Info(string message) {
        Log(message, 2);
    }

    void Debug(string message) {
        Log(message, 3);
    }

private:
    string GetLevelString(int level) {
        switch(level) {
            case 0: return "ERROR";
            case 1: return "WARN";
            case 2: return "INFO";
            case 3: return "DEBUG";
            default: return "UNKNOWN";
        }
    }
};

// Usage
Logger* logger;

int OnInit() {
    logger = new Logger(true, true, true, true, 3);
    logger.Info("Expert Advisor initialized");
    return(INIT_SUCCEEDED);
}

void OnTick() {
    static int tickCount = 0;

    if(tickCount % 100 == 0) {
        logger.Info("Processed " + IntegerToString(tickCount) + " ticks");
    }

    tickCount++;
}

void OnDeinit(const int reason) {
    logger.Info("Expert Advisor stopped. Reason: " + IntegerToString(reason));
    delete logger;
}
```

---

### Example 2: Performance Profiler

```mql5
// Performance profiler using timing functions

class Profiler {
private:
    struct FunctionProfile {
        string name;
        ulong totalTime;
        ulong callCount;
    };

    FunctionProfile profiles[];
    int profileCount;

public:
    void StartFunction(string funcName) {
        // Find or create profile
        int index = FindProfile(funcName);

        if(index == -1) {
            ArrayResize(profiles, profileCount + 1);
            index = profileCount;
            profiles[index].name = funcName;
            profiles[index].totalTime = 0;
            profiles[index].callCount = 0;
            profileCount++;
        }

        profiles[index].callCount++;
    }

    void EndFunction(string funcName) {
        // Implementation requires storing start times
        // This is a simplified version
    }

    void PrintReport() {
        Print("=== Performance Report ===");
        PrintFormat("%-30s %15s %15s %15s", "Function", "Calls", "Total (us)", "Avg (us)");
        Print(StringFormat("-%", "-------", "----", "----", "----"));

        for(int i = 0; i < profileCount; i++) {
            ulong avgTime = profiles[i].callCount > 0 ?
                           profiles[i].totalTime / profiles[i].callCount : 0;

            PrintFormat("%-30s %15llu %15llu %15llu",
                       profiles[i].name,
                       profiles[i].callCount,
                       profiles[i].totalTime,
                       avgTime);
        }
    }

private:
    int FindProfile(string name) {
        for(int i = 0; i < profileCount; i++) {
            if(profiles[i].name == name) return i;
        }
        return -1;
    }
};

// Simpler version with timing
ulong GetFunctionTime(void func()) {
    ulong startTime = GetMicrosecondCount();
    func();
    return GetMicrosecondCount() - startTime;
}

void TestFunction() {
    // Simulate work
    double sum = 0;
    for(int i = 0; i < 1000; i++) {
        sum += MathSin(i);
    }
}

void OnStart() {
    ulong elapsed = GetFunctionTime(TestFunction);
    PrintFormat("TestFunction took %llu microseconds (%.6f seconds)",
               elapsed, elapsed / 1000000.0);
}
```

---

### Example 3: Error Handler

```mql5
// Comprehensive error handling system

class ErrorHandler {
private:
    int lastError;
    string errorContext;

public:
    ErrorHandler() {
        ResetLastError();
        lastError = 0;
        errorContext = "";
    }

    bool CheckError(string context="") {
        lastError = GetLastError();
        if(lastError != 0) {
            errorContext = context;
            LogError();
            return true;
        }
        return false;
    }

    void Clear() {
        ResetLastError();
        lastError = 0;
        errorContext = "";
    }

    int GetLastError() {
        return lastError;
    }

    string GetErrorDescription() {
        return ErrorDescription(lastError);
    }

    void LogError() {
        if(lastError != 0) {
            string msg = "Error in " + errorContext + ": " +
                        IntegerToString(lastError) + " - " +
                        GetErrorDescription();

            Print(msg);
            Alert(msg);
            PlaySound("error.wav");
        }
    }

    bool CheckTradeError(int result) {
        if(!result) {
            return CheckError("Trade operation");
        }
        return false;
    }
};

// Usage
ErrorHandler* errorHandler;

int OnInit() {
    errorHandler = new ErrorHandler();
    return(INIT_SUCCEEDED);
}

void OnTick() {
    errorHandler.Clear();

    MqlTradeRequest request;
    MqlTradeResult result;
    ZeroMemory(request);
    ZeroMemory(result);

    // Setup request
    request.action = TRADE_ACTION_DEAL;
    request.symbol = Symbol();
    request.volume = 0.1;

    // Execute
    if(!OrderSend(request, result)) {
        if(errorHandler.CheckError("OrderSend")) {
            // Handle error
        }
    }
}

void OnDeinit(const int reason) {
    delete errorHandler;
}
```

---

### Example 4: Notification Manager

```mql5
// Smart notification manager with rate limiting

class NotificationManager {
private:
    datetime lastNotificationTime;
    int notificationsInSecond;
    int notificationsInMinute;
    int totalNotifications;

    const int MAX_PER_SECOND = 2;
    const int MAX_PER_MINUTE = 10;

public:
    NotificationManager() {
        lastNotificationTime = 0;
        notificationsInSecond = 0;
        notificationsInMinute = 0;
        totalNotifications = 0;
    }

    bool SendNotification(string message, string sound=NULL) {
        datetime currentTime = TimeCurrent();

        // Reset counters if new minute
        if(currentTime - lastNotificationTime > 60) {
            notificationsInMinute = 0;
        }

        // Check rate limits
        if(notificationsInMinute >= MAX_PER_MINUTE) {
            Print("Notification blocked: Rate limit exceeded (10/minute)");
            return false;
        }

        if(currentTime - lastNotificationTime < 1 && notificationsInSecond >= MAX_PER_SECOND) {
            Print("Notification blocked: Rate limit exceeded (2/second)");
            return false;
        }

        // Send notification
        ResetLastError();

        bool result = ::SendNotification(message);

        if(result) {
            lastNotificationTime = currentTime;

            if(currentTime - lastNotificationTime < 1) {
                notificationsInSecond++;
            } else {
                notificationsInSecond = 1;
            }

            notificationsInMinute++;
            totalNotifications++;

            // Play sound
            if(sound != NULL) {
                PlaySound(sound);
            }

            return true;
        } else {
            Print("Notification failed: ", GetLastError());
            return false;
        }
    }

    void SendTradeNotification(string type, string symbol, double volume, double price) {
        string message = StringFormat("%s %s %.2f @ %.5f", type, symbol, volume, price);
        SendNotification(message, "ok.wav");
    }

    void SendAlertNotification(string alertMessage) {
        SendNotification("ALERT: " + alertMessage, "alert.wav");
    }

    int GetTotalNotifications() {
        return totalNotifications;
    }
};

// Usage
NotificationManager* notificationManager;

int OnInit() {
    notificationManager = new NotificationManager();
    notificationManager.SendNotification("EA started", "ok.wav");
    return(INIT_SUCCEEDED);
}

void OnTrade() {
    if(PositionsTotal() > 0) {
        string type = EnumToString((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE));
        string symbol = PositionGetString(POSITION_SYMBOL);
        double volume = PositionGetDouble(POSITION_VOLUME);
        double price = PositionGetDouble(POSITION_PRICE_OPEN);

        notificationManager.SendTradeNotification(type, symbol, volume, price);
    }
}

void OnDeinit(const int reason) {
    notificationManager.SendNotification("EA stopped. Total notifications: " +
                                         IntegerToString(notificationManager.GetTotalNotifications()));
    delete notificationManager;
}
```

---

## Best Practices

### 1. Error Handling

```mql5
// ALWAYS use ResetLastError() before operations
ResetLastError();
bool result = SomeFunction();
if(!result) {
    int error = GetLastError();
    Print("Error: ", error, " - ", ErrorDescription(error));
}

// Check error code, not just result
if(!OrderOpen(...)) {
    if(GetLastError() == ERR_TRADE_CONTEXT_BUSY) {
        // Retry logic
    }
}
```

### 2. Logging

```mql5
// Use Print() for debugging (non-blocking)
Print("Debug info: ", value);

// Use Comment() for chart info
Comment("Account: ", AccountInfoDouble(ACCOUNT_BALANCE));

// Use Alert() for important events
Alert("Critical: Position closed!");

// Use SendNotification() for mobile alerts
SendNotification("Trade executed on " + Symbol());
```

### 3. Rate Limiting

```mql5
// Respect notification rate limits
class RateLimiter {
private:
    datetime lastCall;
    int callsInSecond;

public:
    bool CanCall() {
        datetime now = TimeCurrent();
        if(now - lastCall >= 1) {
            callsInSecond = 0;
            lastCall = now;
        }
        return ++callsInSecond <= 2;
    }
};
```

### 4. Memory Management

```mql5
// Always delete dynamically created objects
MyClass* obj = new MyClass();
// ... use object ...
delete obj;
obj = NULL;

// Check pointer before use
if(obj != NULL && CheckPointer(obj) != POINTER_INVALID) {
    obj.DoSomething();
}
```

### 5. Resource Cleanup

```mql5
// Clean up resources in OnDeinit
void OnDeinit(const int reason) {
    // Clear comments
    Comment("");

    // Free resources
    ResourceFree("::MyResource");

    // Stop sounds
    PlaySound(NULL);

    // Delete objects
    delete myObject;
}
```

### 6. Performance

```mql5
// Use GetMicrosecondCount() for precision
ulong start = GetMicrosecondCount();
Operation();
ulong elapsed = GetMicrosecondCount() - start;
Print("Operation took: ", elapsed, " microseconds");

// Avoid excessive logging in tight loops
void OnTick() {
    static int counter = 0;
    if(++counter % 1000 == 0) {  // Log every 1000 ticks
        Print("Processed ", counter, " ticks");
    }
}
```

---

## See Also

- [Trading Functions](trading_functions.md)
- [String Functions](strings.md)
- [Indicator Functions](indicators.md)
- [Account Information](https://www.mql5.com/en/docs/account_info)
- [Trade Operations](https://www.mql5.com/en/docs/trading)
- [MQL5 Reference - Common Functions](https://www.mql5.com/en/docs/common)

---

## External Resources

- [MQL5 Common Functions Documentation](https://www.mql5.com/en/docs/common)
- [MQL5 Community Forum](https://www.mql5.com/en/forum)
- [MQL5 Codebase](https://www.mql5.com/en/code)
