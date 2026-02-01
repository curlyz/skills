---
title: Global Variables of the Terminal
source: https://www.mql5.com/en/docs/globals
category: Utilities
priority: CRITICAL
---

# Global Variables of the Terminal

## Table of Contents
- [Overview](#overview)
- [Use Cases](#use-cases)
- [Functions Reference](#functions-reference)
  - [GlobalVariableCheck](#globalvariablecheck)
  - [GlobalVariableTemp](#globalvariabletemp)
  - [GlobalVariableSet](#globalvariableset)
  - [GlobalVariableSetOnCondition](#globalvariablesetoncondition)
  - [GlobalVariableGet](#globalvariableget)
  - [GlobalVariableDel](#globalvariabledel)
  - [GlobalVariablesFlush](#globalvariablesflush)
  - [GlobalVariableName](#globalvariablename)
  - [GlobalVariablesDeleteAll](#globalvariablesdeleteall)
  - [GlobalVariablesTotal](#globalvariablestotal)
- [Practical Examples](#practical-examples)
- [Atomic Operations and Thread Safety](#atomic-operations-and-thread-safety)
- [Lifetime and Persistence](#lifetime-and-persistence)
- [Performance Considerations](#performance-considerations)
- [Best Practices](#best-practices)
- [See Also](#see-also)

---

## Overview

**Global variables of the client terminal** are persistent, terminal-wide storage mechanisms that allow data sharing across all MQL5 programs (Expert Advisors, indicators, and scripts) running within the same MetaTrader 5 terminal instance.

### Key Characteristics

- **Terminal-wide scope**: Accessible from all MQL5 programs running in the same terminal
- **Persistent storage**: Survive program restarts and terminal shutdowns
- **4-week lifetime**: Automatically deleted 4 weeks after last access
- **Access-based refresh**: Both reading AND writing reset the 4-week timer
- **Type: double only**: Store only double-precision floating-point values
- **Atomic operations**: Thread-safe access for multi-EA coordination

### Important Distinction

**DO NOT confuse** terminal global variables with:
- **Program-level global variables**: Variables declared in the global scope of an MQL5 program (limited to that program)
- **GlobalVariableCheck** vs **GlobalVariableTemp**: Temporary global variables exist only during the current terminal session

---

## Use Cases

### 1. Inter-Program Communication
Share data between different Expert Advisors, indicators, and scripts:
- One EA generates signals, another EA executes trades
- Indicator displays data calculated by an EA
- Multiple instances of the same EA coordinate actions

### 2. Shared State Across EAs
Maintain terminal-wide state:
- Global trade counters and statistics
- Session-level risk management
- Coordinated position limits across multiple EAs

### 3. Persistent Storage
Store data that survives program restarts:
- Last execution timestamp
- Cumulative profit/loss tracking
- Configuration settings
- Recovery state for crash recovery

### 4. Mutex and Locking
Implement critical sections for multi-EA synchronization:
- Prevent multiple EAs from trading simultaneously
- Ensure exclusive access to shared resources
- Coordinate entry/exit decisions

---

## Functions Reference

### GlobalVariableCheck

Checks the existence of a global variable with the specified name.

```mql5
bool GlobalVariableCheck(
    string name      // Global variable name
);
```

**Parameters:**
- `name` [in] - Global variable name to check

**Return Value:**
- `true` - if the global variable exists
- `false` - if the global variable does not exist

**Notes:**
- Useful for checking if a variable was created by another program
- Can be used to implement "lazy initialization" patterns

**Example:**
```mql5
// Check if a global variable exists before using it
if (GlobalVariableCheck("SharedSignal")) {
    double signal = GlobalVariableGet("SharedSignal");
    Print("Signal value: ", signal);
} else {
    Print("SharedSignal does not exist");
}
```

**See Also:** [GlobalVariableTime()](#globalvariabletime)

---

### GlobalVariableTemp

Creates a **temporary** global variable that exists only while the terminal is running.

```mql5
bool GlobalVariableTemp(
    string name      // Name of temporary global variable
);
```

**Parameters:**
- `name` [in] - The name of a temporary global variable

**Return Value:**
- `true` - if successful
- `false` - if failed (call GetLastError() for details)

**Notes:**
- **Temporary only**: Exists only while the client terminal is running
- **Not saved to disk**: Deleted on terminal shutdown
- **Not flushed**: GlobalVariablesFlush() does NOT write temporary variables to disk
- **Same API as regular**: Can be accessed and modified the same as regular global variables after creation

**Use Cases:**
- Session-only coordination between programs
- Volatile shared state that should reset on terminal restart
- Temporary locks or flags for multi-EA coordination

**Example:**
```mql5
// Create a temporary lock for coordinating EAs
if (GlobalVariableTemp("TradingLock")) {
    Print("Temporary lock created");
} else {
    Print("Failed to create lock. Error: ", GetLastError());
}
```

**See Also:** [GlobalVariablesFlush()](#globalvariablesflush), [GlobalVariableSetOnCondition()](#globalvariablesetoncondition)

---

### GlobalVariableSet

Sets a new value for a global variable. If the variable does not exist, creates a new one.

```mql5
datetime GlobalVariableSet(
    string name,      // Global variable name
    double value      // New value
);
```

**Parameters:**
- `name` [in] - The name of a global variable
- `value` [in] - New value to set

**Return Value:**
- **Time of last access** (datetime) - if successful
- **0** - if failed (call GetLastError() for details)

**Notes:**
- Creates the variable if it doesn't exist
- Returns the time of last access (useful for tracking)
- Resets the 4-week expiration timer

**Example:**
```mql5
// Set or create a global variable
datetime lastAccess = GlobalVariableSet("LastTradeTime", TimeCurrent());
if (lastAccess > 0) {
    Print("Variable set successfully. Last access: ", TimeToString(lastAccess));
} else {
    Print("Failed to set variable. Error: ", GetLastError());
}
```

**See Also:** [GlobalVariableGet()](#globalvariableget), [GlobalVariableDel()](#globalvariabledel)

---

### GlobalVariableSetOnCondition

**CRITICAL FUNCTION** - Sets the new value of an existing global variable **only if** the current value equals `check_value`. Provides **atomic** access for thread-safe mutex implementation.

```mql5
bool GlobalVariableSetOnCondition(
    string name,        // Global variable name
    double value,       // New value if condition is true
    double check_value  // Value to compare against
);
```

**Parameters:**
- `name` [in] - The name of a global variable
- `value` [in] - New value to set if condition is met
- `check_value` [in] - Current value to check against

**Return Value:**
- `true` - if the variable was updated (condition matched)
- `false` - if the condition did not match or variable doesn't exist

**Error Codes:**
- `ERR_GLOBALVARIABLE_NOT_FOUND (4501)` - Variable doesn't exist

**Critical Feature: Atomic Operation**
- **Thread-safe**: Provides atomic access for mutex implementation
- **Compare-and-swap**: Sets value ONLY if current value matches check_value
- **Multi-EA coordination**: Essential for synchronizing multiple Expert Advisors

**Use Cases:**
- Implementing mutex locks for critical sections
- Coordinating access to shared resources
- Preventing race conditions between multiple EAs

**Example:**
```mql5
// Implement a simple mutex lock
#define LOCK_FREE  0.0
#define LOCKED     1.0

// Try to acquire lock
if (GlobalVariableSetOnCondition("ResourceLock", LOCKED, LOCK_FREE)) {
    // Lock acquired - critical section
    Print("Lock acquired, performing critical operation");

    // Perform work here...

    // Release lock
    GlobalVariableSet("ResourceLock", LOCK_FREE);
} else {
    Print("Failed to acquire lock - resource busy");
}
```

**See Also:** [GlobalVariableTemp()](#globalvariabletemp), [Atomic Operations and Thread Safety](#atomic-operations-and-thread-safety)

---

### GlobalVariableGet

Returns the value of an existing global variable.

```mql5
double GlobalVariableGet(
    string name      // Global variable name
);
```

**Parameters:**
- `name` [in] - The name of a global variable

**Return Value:**
- **Value of the global variable** (double) - if successful
- **0.0** - if variable doesn't exist (check GetLastError())

**Error Handling:**
```mql5
// Always check for errors
double value = GlobalVariableGet("MyVariable");
if (GetLastError() == 0) {
    Print("Variable value: ", value);
} else {
    Print("Variable does not exist");
    ResetLastError();
}
```

**Example:**
```mql5
// Read a shared trading signal
double signal = GlobalVariableGet("TradeSignal");
if (GetLastError() == 0) {
    if (signal > 0) {
        Print("Buy signal detected: ", signal);
    } else if (signal < 0) {
        Print("Sell signal detected: ", signal);
    }
} else {
    Print("No signal available");
    ResetLastError();
}
```

**See Also:** [GlobalVariableSet()](#globalvariableset), [GlobalVariableCheck()](#globalvariablecheck)

---

### GlobalVariableDel

Deletes a global variable from the client terminal.

```mql5
bool GlobalVariableDel(
    string name      // Global variable name
);
```

**Parameters:**
- `name` [in] - Global variable name

**Return Value:**
- `true` - if successful
- `false` - if failed (call GetLastError() for details)

**Notes:**
- Immediate deletion (does not wait for 4-week timeout)
- Useful for cleanup in OnDeinit()
- Also deletes temporary global variables

**Example:**
```mql5
// Clean up on EA removal
void OnDeinit(const int reason) {
    // Delete global variables created by this EA
    GlobalVariableDel("MyEA_LastTrade");
    GlobalVariableDel("MyEA_Signal");
    GlobalVariableDel("MyEA_Lock");

    Print("Global variables cleaned up");
}
```

**See Also:** [GlobalVariablesDeleteAll()](#globalvariablesdeleteall)

---

### GlobalVariablesFlush

**Forcibly** saves contents of all global variables to disk.

```mql5
void GlobalVariablesFlush();
```

**Parameters:**
- None

**Return Value:**
- No return value

**Critical Purpose:**
- Prevents data loss on sudden computer failure
- Terminal normally writes global variables on shutdown
- Crashes/power failures can cause data loss without explicit flush

**Important Note:**
- **Temporary global variables are NOT flushed** - they exist only in memory

**When to Use:**
- After critical updates to global variables
- Before potentially risky operations
- Periodically in long-running EAs
- Before major trade decisions

**Example:**
```mql5
// After updating critical global state
GlobalVariableSet("CriticalState", someValue);

// Ensure it's written to disk immediately
GlobalVariablesFlush();

Print("Critical state saved to disk");
```

**See Also:** [GlobalVariableTemp()](#globalvariabletemp)

---

### GlobalVariableName

Returns the name of a global variable by its ordinal number in the list.

```mql5
string GlobalVariableName(
    int index      // Index in the list (0 to GlobalVariablesTotal()-1)
);
```

**Parameters:**
- `index` [in] - Sequence number in the list of global variables
  - Must be >= 0
  - Must be < GlobalVariablesTotal()

**Return Value:**
- **Global variable name** (string) - if successful
- Empty string - if index is out of range (call GetLastError())

**Use Cases:**
- Iterating through all global variables
- Debugging and inspection
- Finding variables by pattern

**Example:**
```mql5
// List all global variables
void ListGlobalVariables() {
    int total = GlobalVariablesTotal();
    Print("Total global variables: ", total);

    for (int i = 0; i < total; i++) {
        string name = GlobalVariableName(i);
        double value = GlobalVariableGet(name);

        Print("Variable[", i, "]: ", name, " = ", value);
    }
}
```

**See Also:** [GlobalVariablesTotal()](#globalvariablestotal)

---

### GlobalVariablesDeleteAll

Deletes global variables with the specified prefix in their names.

```mql5
int GlobalVariablesDeleteAll(
    string prefix=""      // Prefix to match
);
```

**Parameters:**
- `prefix` [in] - Prefix of variable names to delete
  - Empty string ("") - deletes ALL global variables
  - "MyEA_" - deletes only variables starting with "MyEA_"

**Return Value:**
- **Number of deleted variables** (int)

**Use Cases:**
- Cleanup of EA-specific variables on deinitialization
- Batch deletion of related variables
- Resetting application state

**Example:**
```mql5
// Delete all variables created by this EA
void OnDeinit(const int reason) {
    int deleted = GlobalVariablesDeleteAll("MyEA_");
    Print("Deleted ", deleted, " global variables");
}

// Delete ALL global variables (use with caution!)
int deleted = GlobalVariablesDeleteAll();
Print("Deleted ALL ", deleted, " global variables");
```

**See Also:** [GlobalVariableDel()](#globalvariabledel)

---

### GlobalVariableTime

Returns the time of the last access to a global variable.

```mql5
datetime GlobalVariableTime(
    string name      // Global variable name
);
```

**Parameters:**
- `name` [in] - The name of a global variable

**Return Value:**
- **Time of last access** (datetime) - if successful
- **0** - if variable doesn't exist or error occurred

**What Resets Last Access Time:**
- `GlobalVariableSet()` - Setting value
- `GlobalVariableGet()` - Reading value
- `GlobalVariableCheck()` - Checking existence
- `GlobalVariableSetOnCondition()` - Conditional set operation

**Use Cases:**
- Check variable age and expiration
- Monitor activity on shared variables
- Detect stale locks or orphaned state
- Debug timing issues

**Example:**
```mql5
// Check if variable is old and should be refreshed
datetime lastAccess = GlobalVariableTime("SharedState");
if (lastAccess > 0) {
    int hoursOld = (int)((TimeCurrent() - lastAccess) / 3600);

    if (hoursOld > 24 * 20) {  // 20 days old
        Print("Variable is ", hoursOld, " hours old");
        Print("Will be deleted in approximately ", 28 * 24 - hoursOld, " hours");
    }
}

// Detect stale lock
datetime lockTime = GlobalVariableTime("TradeLock");
if (lockTime > 0 && (TimeCurrent() - lockTime) > 600) {  // 10 minutes
    Print("WARNING: Lock appears stale (locked 10+ minutes ago)");
    // Consider forcing lock reset
}
```

**See Also:** [GlobalVariableCheck()](#globalvariablecheck), [Lifetime and Persistence](#lifetime-and-persistence)

---

### GlobalVariablesTotal

Returns the total number of global variables in the client terminal.

```mql5
int GlobalVariablesTotal();
```

**Parameters:**
- None

**Return Value:**
- **Number of global variables** (int)

**Use Cases:**
- Iterating through all variables (with GlobalVariableName)
- Debugging and monitoring
- Checking if terminal has too many variables

**Example:**
```mql5
// Check and log global variable count
int total = GlobalVariablesTotal();
Print("Current global variables: ", total);

// Warn if too many
if (total > 100) {
    Print("WARNING: Too many global variables! Consider cleanup.");
}
```

**See Also:** [GlobalVariableName()](#globalvariablename)

---

## Practical Examples

### Example 1: Sharing Trading Signals Between EAs

**Scenario:** One EA analyzes the market and generates signals, while another EA executes trades based on those signals.

**Signal Generator EA:**
```mql5
// SignalGeneratorEA.mq5
#define SIGNAL_BUY   1.0
#define SIGNAL_SELL -1.0
#define SIGNAL_NONE  0.0

void OnTick() {
    double signal = AnalyzeMarket();

    // Update shared signal
    if (signal != SIGNAL_NONE) {
        GlobalVariableSet("Shared_TradeSignal", signal);
        GlobalVariableSet("Shared_SignalTime", TimeCurrent());
        GlobalVariablesFlush();  // Ensure signal is saved
    }
}

double AnalyzeMarket() {
    // Your analysis logic here
    // Return SIGNAL_BUY, SIGNAL_SELL, or SIGNAL_NONE
    return SIGNAL_NONE;  // Placeholder
}
```

**Signal Executor EA:**
```mql5
// SignalExecutorEA.mq5
#define SIGNAL_BUY   1.0
#define SIGNAL_SELL -1.0
#define SIGNAL_NONE  0.0
#define SIGNAL_TIMEOUT 3600  // 1 hour

void OnTick() {
    // Check if signal exists
    if (!GlobalVariableCheck("Shared_TradeSignal")) {
        return;
    }

    // Get signal and timestamp
    double signal = GlobalVariableGet("Shared_TradeSignal");
    datetime signalTime = (datetime)GlobalVariableGet("Shared_SignalTime");

    // Check if signal is too old
    if (TimeCurrent() - signalTime > SIGNAL_TIMEOUT) {
        Print("Signal too old, ignoring");
        return;
    }

    // Execute trade based on signal
    if (signal == SIGNAL_BUY) {
        ExecuteBuy();
        ClearSignal();
    } else if (signal == SIGNAL_SELL) {
        ExecuteSell();
        ClearSignal();
    }
}

void ClearSignal() {
    GlobalVariableSet("Shared_TradeSignal", SIGNAL_NONE);
}

void ExecuteBuy() {
    // Your buy execution logic
    Print("Executing buy order");
}

void ExecuteSell() {
    // Your sell execution logic
    Print("Executing sell order");
}
```

---

### Example 2: Implementing a Global Mutex Lock

**Scenario:** Prevent multiple EAs from trading on the same symbol simultaneously.

```mql5
// GlobalMutex.mqh - Include file
#ifndef GLOBALMUTEX_MQH
#define GLOBALMUTEX_MQH

#define MUTEX_FREE  0.0
#define MUTEX_LOCKED 1.0

// Try to acquire lock with timeout
bool AcquireLock(string lockName, int timeoutSeconds = 10) {
    datetime startTime = TimeCurrent();

    while (TimeCurrent() - startTime < timeoutSeconds) {
        // Try atomic compare-and-swap
        if (GlobalVariableSetOnCondition(lockName, MUTEX_LOCKED, MUTEX_FREE)) {
            return true;  // Lock acquired
        }

        Sleep(100);  // Wait 100ms before retry
    }

    return false;  // Timeout
}

// Release lock
void ReleaseLock(string lockName) {
    GlobalVariableSet(lockName, MUTEX_FREE);
}

// RAII-style lock guard (C++ style)
class CLockGuard {
private:
    string m_lockName;
    bool m_locked;

public:
    CLockGuard(string lockName, int timeoutSeconds = 10) : m_lockName(lockName) {
        m_locked = AcquireLock(lockName, timeoutSeconds);
    }

    ~CLockGuard() {
        if (m_locked) {
            ReleaseLock(m_lockName);
        }
    }

    bool IsLocked() { return m_locked; }
};

#endif
```

**Usage in EA:**
```mql5
// MyEA.mq5
#include <GlobalMutex.mqh>

void OnTick() {
    // Acquire lock using RAII pattern
    CLockGuard lock("EURUSD_TradingLock", 10);

    if (!lock.IsLocked()) {
        Print("Failed to acquire lock - another EA is trading");
        return;
    }

    // Critical section - exclusive access
    Print("Lock acquired, executing trade logic");

    // Your trading logic here...
    // Lock will be automatically released when lock goes out of scope
}
```

---

### Example 3: Coordinating Multiple EA Instances

**Scenario:** Limit the total number of open positions across multiple instances of the same EA.

```mql5
// PositionManager.mqh
string GLOBAL_POSITION_COUNT = "PositionManager_TotalPositions";
string GLOBAL_POSITION_LIMIT = "PositionManager_PositionLimit";
int MAX_POSITIONS = 5;

void InitializePositionManager() {
    // Initialize counter if not exists
    if (!GlobalVariableCheck(GLOBAL_POSITION_COUNT)) {
        GlobalVariableSet(GLOBAL_POSITION_COUNT, 0);
    }

    // Set limit
    GlobalVariableSet(GLOBAL_POSITION_LIMIT, MAX_POSITIONS);
}

bool CanOpenPosition() {
    double count = GlobalVariableGet(GLOBAL_POSITION_COUNT);
    double limit = GlobalVariableGet(GLOBAL_POSITION_LIMIT);

    return (count < limit);
}

bool IncrementPositionCount() {
    // Atomic increment using conditional set
    double current = GlobalVariableGet(GLOBAL_POSITION_COUNT);
    return GlobalVariableSetOnCondition(
        GLOBAL_POSITION_COUNT,
        current + 1,
        current
    );
}

void DecrementPositionCount() {
    double current = GlobalVariableGet(GLOBAL_POSITION_COUNT);
    if (current > 0) {
        GlobalVariableSet(GLOBAL_POSITION_COUNT, current - 1);
    }
}
```

**Usage in EA:**
```mql5
// MyEA.mq5
#include <PositionManager.mqh>

int OnInit() {
    InitializePositionManager();
    return INIT_SUCCEEDED;
}

void OnTick() {
    if (!CanOpenPosition()) {
        Print("Position limit reached, skipping trade");
        return;
    }

    // Try to increment counter atomically
    if (!IncrementPositionCount()) {
        Print("Failed to increment position count (race condition)");
        return;
    }

    // Open position
    if (OpenPosition()) {
        Print("Position opened successfully");
    } else {
        // Rollback counter if position failed
        DecrementPositionCount();
    }
}

void OnDeinit(const int reason) {
    // Decrement counter when EA is removed
    DecrementPositionCount();
}
```

---

## Atomic Operations and Thread Safety

### Understanding GlobalVariableSetOnCondition

**Why is it critical?**

In multi-EA environments, race conditions can occur:
```mql5
// DANGEROUS - Race condition!
if (GlobalVariableGet("Lock") == 0) {
    // Another EA could execute here simultaneously
    GlobalVariableSet("Lock", 1);  // Both EAs think they have the lock!
}
```

**The Solution - Atomic Compare-and-Swap:**
```mql5
// SAFE - Atomic operation
if (GlobalVariableSetOnCondition("Lock", 1, 0)) {
    // This code executes ONLY if lock was 0
    // And lock is now set to 1 atomically
}
```

### Mutex Implementation Patterns

#### Pattern 1: Simple Spin Lock
```mql5
void WaitForLock(string lockName, int maxAttempts = 100) {
    for (int i = 0; i < maxAttempts; i++) {
        if (GlobalVariableSetOnCondition(lockName, 1, 0)) {
            return;  // Lock acquired
        }
        Sleep(50);  // Wait 50ms
    }
    Print("Failed to acquire lock after ", maxAttempts, " attempts");
}

void ReleaseLock(string lockName) {
    GlobalVariableSet(lockName, 0);
}
```

#### Pattern 2: Lock with Owner ID
```mql5
bool AcquireLock(string lockName, int ownerId, int timeoutSec = 10) {
    datetime start = TimeCurrent();

    while (TimeCurrent() - start < timeoutSec) {
        double current = GlobalVariableGet(lockName);

        // Lock is free
        if (current == 0) {
            if (GlobalVariableSetOnCondition(lockName, (double)ownerId, 0)) {
                return true;
            }
        }
        // Lock is owned by us (reentrant)
        else if (current == ownerId) {
            return true;
        }

        Sleep(100);
    }

    return false;
}

bool ReleaseLock(string lockName, int ownerId) {
    double current = GlobalVariableGet(lockName);
    if (current == ownerId) {
        return GlobalVariableSetOnCondition(lockName, 0, ownerId);
    }
    return false;
}
```

### Best Practices for Thread Safety

1. **Always use GlobalVariableSetOnCondition for locks** - Never check-then-set separately
2. **Keep critical sections short** - Minimize time holding locks
3. **Use timeouts** - Never wait indefinitely for locks
4. **Implement rollback logic** - Handle failures gracefully
5. **Use RAII patterns** - Automatic lock release (C++ style classes in MQL5)
6. **Avoid nested locks** - Can cause deadlocks
7. **Document lock order** - If multiple locks needed, always acquire in same order

---

## Lifetime and Persistence

### Global Variable Lifecycle

```
Creation (GlobalVariableSet or GlobalVariableTemp)
    ↓
Active (Read/Write operations reset 4-week timer)
    ↓
4 Weeks of Inactivity
    ↓
Automatic Deletion
```

### Temporary vs Permanent Global Variables

| Aspect | Permanent | Temporary |
|--------|-----------|-----------|
| **Creation** | `GlobalVariableSet()` | `GlobalVariableTemp()` |
| **Lifetime** | 4 weeks since last access | Current terminal session only |
| **Disk Persistence** | Saved to disk on shutdown/flush | Never written to disk |
| **Survives Terminal Restart** | Yes | No |
| **Use Case** | Long-term state, crash recovery | Session coordination, locks |

### When to Use Each Type

**Use Permanent (GlobalVariableSet) for:**
- Configuration settings
- Statistics and counters
- Recovery state
- Long-term coordination

**Use Temporary (GlobalVariableTemp) for:**
- Mutex locks (don't need to persist)
- Session-only flags
- Volatile coordination state
- Temporary computation results

### Expiration Timer Behavior

**What resets the 4-week timer:**
- `GlobalVariableSet()` - Setting value
- `GlobalVariableGet()` - Reading value
- `GlobalVariableCheck()` - Checking existence
- `GlobalVariableSetOnCondition()` - Conditional set
- `GlobalVariableTime()` - Getting last access time

**What doesn't reset the timer:**
- `GlobalVariableName()` - Getting name by index
- `GlobalVariablesTotal()` - Getting count

**Important:** Any access to the variable (including just checking if it exists) refreshes the 4-week expiration timer. This means frequently-used variables will persist indefinitely.

---

## Performance Considerations

### Performance Impact

Global variable operations have minimal performance impact:
- **Read/Write**: ~microseconds (fast)
- **Disk flush**: ~milliseconds (only when needed)
- **Thread-safe operations**: Slight overhead for atomic operations

### Optimization Strategies

1. **Cache frequently accessed values**
   ```mql5
   // Instead of:
   if (GlobalVariableGet("Setting") > threshold) { }

   // Use:
   static double cachedSetting = 0;
   static datetime lastUpdate = 0;

   if (TimeCurrent() - lastUpdate > 60) {  // Update every minute
       cachedSetting = GlobalVariableGet("Setting");
       lastUpdate = TimeCurrent();
   }

   if (cachedSetting > threshold) { }
   ```

2. **Batch operations**
   ```mql5
   // Instead of multiple flushes
   GlobalVariableSet("Var1", val1);
   GlobalVariablesFlush();

   GlobalVariableSet("Var2", val2);
   GlobalVariablesFlush();

   // Use single flush
   GlobalVariableSet("Var1", val1);
   GlobalVariableSet("Var2", val2);
   GlobalVariablesFlush();  // Single flush for all
   ```

3. **Avoid busy-wait loops**
   ```mql5
   // BAD - Busy wait
   while (GlobalVariableGet("Lock") != 0) {
       // Wastes CPU
   }

   // GOOD - Sleep between checks
   while (GlobalVariableGet("Lock") != 0) {
       Sleep(100);  // Sleep 100ms
   }
   ```

### When to Use GlobalVariablesFlush

**DO use when:**
- After critical state updates
- Before risky operations
- Periodically in long-running applications (every few minutes)
- On shutdown (OnDeinit)

**DON'T overuse:**
- Not needed after every set (terminal flushes on shutdown)
- Avoid in tight loops (performance impact)
- Not needed for temporary variables (they're never flushed)

---

## Best Practices

### Naming Conventions

**Use prefixes to avoid conflicts:**
```mql5
// Good - Namespaced
"StrategyA_Signal"
"StrategyB_PositionCount"

// Bad - Generic names (conflicts likely)
"Signal"
"PositionCount"
```

**Recommended patterns:**
- `{EAName}_{VariableName}` - EA-specific variables
- `{Symbol}_{VariableName}` - Symbol-specific state
- `Global_{VariableName}` - Truly global variables
- `Temp_{VariableName}` - Temporary variables (though better to use GlobalVariableTemp)

### Initialization Checks

**Always check if variables exist before use:**
```mql5
// Pattern: Initialize if not exists
void InitializeGlobalVar(string name, double defaultValue) {
    if (!GlobalVariableCheck(name)) {
        GlobalVariableSet(name, defaultValue);
    }
}
```

### Cleanup on Deinitialization

**Always clean up your variables:**
```mql5
void OnDeinit(const int reason) {
    // Clean up all variables created by this EA
    GlobalVariablesDeleteAll("MyEA_");

    Print("Cleaned up global variables");
}
```

### Error Handling

**Always handle errors:**
```mql5
double value = GlobalVariableGet("MyVar");
if (GetLastError() != 0) {
    Print("Error reading global variable: ", GetLastError());
    ResetLastError();
    return;
}
```

### Thread Safety

**For multi-EA environments:**
- Use `GlobalVariableSetOnCondition` for locks
- Never assume atomic read-modify-write
- Implement proper mutex patterns
- Keep critical sections short

### Documentation

**Document your global variables:**
```mql5
/*
 * Global Variables Used by This EA:
 *
 * Name                | Type      | Description
 * --------------------|-----------|----------------------------------
 * MyEA_Signal         | double    | Current trading signal (1=buy, -1=sell, 0=none)
 * MyEA_LastTradeTime  | datetime  | Timestamp of last trade
 * MyEA_PositionCount  | int       | Number of open positions managed by this EA
 *
 * Temporary Variables:
 * MyEA_Lock           | double    | Mutex lock (0=free, 1=locked) - Temporary only
 */
```

---

## See Also

### Related Documentation
- [Common Functions](common_functions.md) - Terminal-wide utility functions
- [Event Handling](event_handling.md) - OnInit, OnDeinit lifecycle management
- [Trading Functions](trading_functions.md) - Order execution and position management

### External Resources
- [Official MQL5 Documentation](https://www.mql5.com/en/docs/globals)
- [Synchronizing Programs Using Global Variables](https://www.mql5.com/en/book/common/globals/globals_condition)
- [Global Variables of the MetaTrader 5 Terminal (Article)](https://www.mql5.com/en/articles/2744)

---

## Quick Reference

| Function | Purpose | Returns |
|----------|---------|---------|
| `GlobalVariableCheck(name)` | Check if variable exists | bool |
| `GlobalVariableTemp(name)` | Create temporary variable | datetime |
| `GlobalVariableSet(name, value)` | Set/create variable | datetime |
| `GlobalVariableSetOnCondition(name, value, check)` | Atomic conditional set | bool |
| `GlobalVariableGet(name)` | Get variable value | double |
| `GlobalVariableDel(name)` | Delete variable | bool |
| `GlobalVariablesFlush()` | Force write to disk | void |
| `GlobalVariableName(index)` | Get name by index | string |
| `GlobalVariableTime(name)` | Get last access time | datetime |
| `GlobalVariablesDeleteAll(prefix)` | Delete multiple by prefix | int (count) |
| `GlobalVariablesTotal()` | Get total count | int |

---

**Version:** 1.0
**Last Updated:** 2025-02-01
**Source:** [MQL5 Official Documentation](https://www.mql5.com/en/docs/globals)
