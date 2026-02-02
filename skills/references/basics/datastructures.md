# Data Structures in MQL5

MQL5 provides a rich set of data structures through its Standard Library, enabling efficient data organization and manipulation. This document covers the most commonly used data structures.

## Overview

The Standard Library includes implementations for:
- **Dynamic Arrays** (`CArrayObj`, `CArrayDouble`, `CArrayInt`, etc.)
- **Lists** (`CList`)
- **Queues** (`CQueue`)
- **Stacks** (`CStack`)
- **Maps** (`CMap`)
- **Strings** (`CString`)

All data structures are located in `MQL5/Include/Arrays/` and `MQL5/Include/Containers/`.

## Dynamic Arrays

MQL5 provides both built-in dynamic arrays and template-based array classes from the Standard Library.

### Built-in Dynamic Arrays

Native arrays with automatic memory management:

```mql5
// Declaration
double prices[];
string symbols[];

// Resizing
ArrayResize(prices, 100);

// Access
prices[0] = 1.2345;

// Get size
int size = ArraySize(prices);

// Remove elements
ArrayRemove(prices, 0, 10);  // Remove 10 elements from index 0

// Free memory
ArrayFree(prices);

// Sorting
ArraySort(prices);  // Ascending
ArraySort(prices, 0, WHOLE_ARRAY, 0, MODE_DESCEND);  // Descending

// Series array (index 0 = current bar)
ArraySetAsSeries(prices, true);
```

### Array Series Flag

For price data, use series arrays where index 0 represents the current bar:

```mql5
double close[];
CopyClose(Symbol(), Period(), 0, 100, close);
ArraySetAsSeries(close, true);

// Now close[0] is the current bar, close[1] is previous
```

### Array Operations

#### Searching
```mql5
double prices[] = {1.1, 1.2, 1.3, 1.4, 1.5};

// Find minimum/maximum
int minIndex = ArrayMinimum(prices);
int maxIndex = ArrayMaximum(prices);

// Binary search (requires sorted array)
ArraySort(prices);
int found = ArrayBsearch(prices, 1.3);  // Returns index if found

// Linear search
for(int i = 0; i < ArraySize(prices); i++) {
    if(prices[i] == 1.3) {
        Print("Found at index: ", i);
        break;
    }
}
```

#### Copying
```mql5
double source[100];
double destination[];

// Copy entire array
ArrayCopy(destination, source);

// Copy subset
ArrayCopy(destination, source, 0, 10, 20);  // Copy 20 elements from index 10

// Copy between arrays of different sizes
ArrayResize(destination, ArraySize(source));
ArrayCopy(destination, source);
```

#### Multidimensional Arrays
```mql5
// 2D array
double matrix[10][20];

// Dynamic 2D array
double dynamic_matrix[];
ArrayResize(dynamic_matrix, 10);
for(int i = 0; i < 10; i++) {
    ArrayResize(dynamic_matrix[i], 20);
}

// Access
matrix[0][0] = 1.0;
dynamic_matrix[0][0] = 1.0;
```

### Standard Library Array Classes

Template-based array classes for specific types:

```mql5
#include <Arrays/ArrayInt.mqh>
#include <Arrays/ArrayDouble.mqh>
#include <Arrays/ArrayString.mqh>
#include <Arrays/ArrayObj.mqh>

// Integer array
CArrayInt intArray;
intArray.Add(10);
intArray.Add(20);
intArray.Add(30);

// Access
int value = intArray.At(0);

// Remove
intArray.Delete(0);

// Clear all
intArray.Clear();

// Double array
CArrayDouble doubleArray;
doubleArray.Add(1.2345);

// Object array (stores pointers to CObject-derived objects)
CArrayObj objArray;
objArray.Add(new MyObject());
```

### CArrayObj - Object Array

Stores pointers to objects derived from `CObject`:

```mql5
#include <Arrays/ArrayObj.mqh>

class MyData : public CObject {
public:
    double value;
    string name;

    MyData(double v, string n) : value(v), name(n) {}
};

CArrayObj dataList;

// Add objects
dataList.Add(new MyData(1.23, "EURUSD"));
dataList.Add(new MyData(2.34, "GBPUSD"));

// Access
MyData* data = dataList.At(0);
if(data != NULL) {
    Print(data.name, " = ", data.value);
}

// Iterate
for(int i = 0; i < dataList.Total(); i++) {
    MyData* item = dataList.At(i);
    // Process item
}

// Cleanup (delete objects before clearing array)
for(int i = dataList.Total() - 1; i >= 0; i--) {
    delete dataList.At(i);
}
dataList.Clear();
```

## Linked Lists

`CList` provides a doubly-linked list implementation:

```mql5
#include <Arrays/List.mqh>

class MyNode : public CObject {
public:
    int value;

    MyNode(int v) : value(v) {}
};

CList list;

// Add to end
list.Add(new MyNode(10));

// Add to beginning
list.Add(new MyNode(5));  // Adds after current node

// Insert at position
CListCursor cursor;
cursor.SetList(list);
if(cursor.Insert(new MyNode(7), 1)) {
    Print("Inserted at position 1");
}

// Get first/last
MyNode* first = list.GetFirstNode();
MyNode* last = list.GetLastNode();

// Traverse using iterator
for(CListNode* node = list.GetFirstNode(); node != NULL; node = node.Next()) {
    MyNode* data = node.GetValue();
    Print(data.value);
}

// Remove
list.Delete(list.GetFirstNode());

// Size
int count = list.Total();

// Clear
list.Clear();
```

### CListCursor

Provides navigation through the list:

```mql5
CList list;
// ... add items ...

CListCursor cursor;
cursor.SetList(list);

// Move to first
cursor.First();

// Move to last
cursor.Last();

// Move next/previous
while(cursor.Next()) {
    CObject* obj = cursor.GetCurrent();
    // Process
}

// Insert at current position
cursor.Insert(new MyNode(100));

// Delete current
cursor.Delete();
```

## Queues

`CQueue` implements FIFO (First-In-First-Out) behavior:

```mql5
#include <Arrays/Queue.mqh>

class Task : public CObject {
public:
    string description;

    Task(string desc) : description(desc) {}
};

CQueue taskQueue;

// Enqueue (add to back)
taskQueue.Enqueue(new Task("Task 1"));
taskQueue.Enqueue(new Task("Task 2"));
taskQueue.Enqueue(new Task("Task 3"));

// Dequeue (remove from front)
Task* currentTask = taskQueue.Dequeue();
if(currentTask != NULL) {
    Print("Processing: ", currentTask.description);
    delete currentTask;
}

// Peek at front without removing
Task* nextTask = taskQueue.Peek();
if(nextTask != NULL) {
    Print("Next task: ", nextTask.description);
}

// Check if empty
if(taskQueue.IsEmpty()) {
    Print("No tasks");
}

// Get size
int size = taskQueue.Total();

// Clear queue
while(!taskQueue.IsEmpty()) {
    delete taskQueue.Dequeue();
}
```

### Queue Use Case: Event Processing

```mql5
// Event queue for processing trading signals
class SignalEvent : public CObject {
public:
    datetime time;
    int type;  // 1=buy, -1=sell
    double price;

    SignalEvent(datetime t, int ty, double p) : time(t), type(ty), price(p) {}
};

CQueue signalQueue;

//+------------------------------------------------------------------+
//| Add signal to queue                                              |
//+------------------------------------------------------------------+
void AddSignal(int type, double price) {
    SignalEvent* signal = new SignalEvent(TimeCurrent(), type, price);
    signalQueue.Enqueue(signal);
}

//+------------------------------------------------------------------+
//| Process signals from queue                                       |
//+------------------------------------------------------------------+
void ProcessSignals() {
    while(!signalQueue.IsEmpty()) {
        SignalEvent* signal = signalQueue.Dequeue();
        if(signal.type == 1) {
            // Execute buy
            ExecuteBuy(signal.price);
        } else if(signal.type == -1) {
            // Execute sell
            ExecuteSell(signal.price);
        }
        delete signal;
    }
}
```

## Stacks

`CStack` implements LIFO (Last-In-First-Out) behavior:

```mql5
#include <Arrays/Stack.mqh>

class State : public CObject {
public:
    string name;
    double value;

    State(string n, double v) : name(n), value(v) {}
};

CStack stateStack;

// Push onto stack
stateStack.Push(new State("State1", 1.0));
stateStack.Push(new State("State2", 2.0));
stateStack.Push(new State("State3", 3.0));

// Pop from stack
State* currentState = stateStack.Pop();
if(currentState != NULL) {
    Print("Current: ", currentState.name, " = ", currentState.value);
    delete currentState;
}

// Peek at top without removing
State* topState = stateStack.Peek();
if(topState != NULL) {
    Print("Top: ", topState.name);
}

// Check if empty
if(stateStack.IsEmpty()) {
    Print("Stack is empty");
}

// Get size
int size = stateStack.Total();

// Clear stack
while(!stateStack.IsEmpty()) {
    delete stateStack.Pop();
}
```

### Stack Use Case: Undo/Redo

```mql5
// Undo stack for trading operations
class TradeAction : public CObject {
public:
    int action;  // 1=open, 2=close, 3=modify
    ulong ticket;
    double price;
    double sl;
    double tp;

    TradeAction(int a, ulong t, double p, double s, double tpp)
        : action(a), ticket(t), price(p), sl(s), tp(tpp) {}
};

CStack undoStack;

//+------------------------------------------------------------------+
//| Save action to undo stack                                        |
//+------------------------------------------------------------------+
void SaveAction(int action, ulong ticket, double price, double sl, double tp) {
    TradeAction* tradeAction = new TradeAction(action, ticket, price, sl, tp);
    undoStack.Push(tradeAction);
}

//+------------------------------------------------------------------+
//| Undo last action                                                |
//+------------------------------------------------------------------+
void Undo() {
    if(!undoStack.IsEmpty()) {
        TradeAction* action = undoStack.Pop();
        switch(action.action) {
            case 1:  // Open position - close it
                ClosePosition(action.ticket);
                break;
            case 2:  // Close position - reopen it
                OpenPosition(action.price, action.sl, action.tp);
                break;
            case 3:  // Modify - revert
                ModifyPosition(action.ticket, action.sl, action.tp);
                break;
        }
        delete action;
    }
}
```

## Maps (Dictionaries)

`CMap` provides key-value pair storage:

```mql5
#include <Arrays/Map.mqh>

CMap<string, double> symbolMap;

// Insert key-value pairs
symbolMap.Insert("EURUSD", 1.1234);
symbolMap.Insert("GBPUSD", 1.3456);
symbolMap.Insert("USDJPY", 110.50);

// Lookup value
double price;
if(symbolMap.Lookup("EURUSD", price)) {
    Print("EURUSD price: ", price);
}

// Check if key exists
if(symbolMap.HasKey("GBPUSD")) {
    Print("GBPUSD exists in map");
}

// Delete key
symbolMap.Delete("USDJPY");

// Get count
int count = symbolMap.Total();

// Clear all
symbolMap.Clear();

// Iterate
for(int i = 0; i < symbolMap.Total(); i++) {
    string key;
    double value;
    if(symbolMap.GetByIndex(i, key, value)) {
        Print(key, " = ", value);
    }
}
```

### Custom Map with Objects

```mql5
#include <Arrays/Map.mqh>

class PositionInfo : public CObject {
public:
    ulong ticket;
    double openPrice;
    double lots;
    int direction;

    PositionInfo(ulong t, double p, double l, int d)
        : ticket(t), openPrice(p), lots(l), direction(d) {}
};

CMap<string, PositionInfo*> positionMap;

// Add position
string key = IntegerToString(TimeCurrent());
positionMap.Insert(key, new PositionInfo(12345, 1.1000, 0.1, 1));

// Find position
PositionInfo* info;
if(positionMap.Lookup(key, info)) {
    Print("Ticket: ", info.ticket, " Price: ", info.openPrice);
}

// Cleanup (important for object maps)
for(int i = positionMap.Total() - 1; i >= 0; i--) {
    string key;
    PositionInfo* info;
    if(positionMap.GetByIndex(i, key, info)) {
        delete info;
    }
}
positionMap.Clear();
```

## String Handling

### CString Class

Enhanced string manipulation:

```mql5
#include <Strings/String.mqh>

CString text;

// Assignment
text.Assign("Hello World");

// Append
text.Append(" - MQL5");

// Format
text.Format("Price: %.5f", 1.12345);

// Substring
CString sub = text.SubString(0, 5);  // First 5 characters

// Trim
text.Trim();
text.TrimLeft();
text.TrimRight();

// Replace
text.Replace("World", "MQL5");

// Split
CStringArray parts;
text.Split(" ", parts);

// Join
CString joined;
joined.Join(parts, ",");

// Compare
if(text.Compare("Hello") == 0) {
    Print("Equal");
}

// Find
int pos = text.Find("MQL5");
if(pos >= 0) {
    Print("Found at position: ", pos);
}
```

### String Operations

```mql5
// Built-in string functions
string text = "Hello World";

// Length
int len = StringLen(text);

// Substring
string sub = StringSubstr(text, 0, 5);  // "Hello"

// Find
int pos = StringFind(text, "World");

// Replace
StringReplace(text, "World", "MQL5");

// Trim
StringTrimLeft(text);
StringTrimRight(text);

// Split
string parts[];
StringSplit("EURUSD,GBPUSD,USDJPY", ',', parts);

// Case conversion
StringToUpper(text);
StringToLower(text);

// Format
string formatted = StringFormat("Price: %.5f", 1.12345);
```

## Performance Tips

### 1. Array Resizing
Minimize array resize operations:

```mql5
// Bad: Frequent resizing
for(int i = 0; i < 1000; i++) {
    ArrayResize(arr, i + 1);
    arr[i] = i;
}

// Good: Resize once
ArrayResize(arr, 1000);
for(int i = 0; i < 1000; i++) {
    arr[i] = i;
}
```

### 2. Preallocate Memory
For Standard Library containers:

```mql5
CArrayObj array;
array.Reserve(1000);  // Preallocate space
```

### 3. Use Built-in Arrays When Possible
Native arrays are faster than Standard Library classes:

```mql5
// Faster
double prices[100];

// Slower but more flexible
CArrayDouble prices;
```

### 4. Avoid Deep Copies
Use references and pointers:

```mql5
// Bad
MyClass obj = array.At(i);

// Good
MyClass* obj = array.At(i);
```

### 5. Proper Cleanup
Always delete objects:

```mql5
// Before clearing object array
for(int i = objArray.Total() - 1; i >= 0; i--) {
    delete objArray.At(i);
}
objArray.Clear();
```

## Complete Example: Trade Manager with Data Structures

```mql5
//+------------------------------------------------------------------+
//| Trade Manager using Data Structures                             |
//+------------------------------------------------------------------+
#include <Arrays/ArrayObj.mqh>
#include <Arrays/List.mqh>
#include <Arrays/Queue.mqh>
#include <Arrays/Map.mqh>

// Trade signal structure
class TradeSignal : public CObject {
public:
    datetime time;
    string symbol;
    int direction;  // 1=buy, -1=sell
    double price;
    double sl;
    double tp;

    TradeSignal(string sym, int dir, double p, double s, double t)
        : symbol(sym), direction(dir), price(p), sl(s), tp(t) {
        time = TimeCurrent();
    }
};

// Position info structure
class PositionData : public CObject {
public:
    ulong ticket;
    string symbol;
    double openPrice;
    double lots;
    datetime openTime;

    PositionData(ulong t, string s, double p, double l)
        : ticket(t), symbol(s), openPrice(p), lots(l) {
        openTime = TimeCurrent();
    }
};

// Trade Manager class
class CTradeManager {
private:
    CArrayObj* m_activeSignals;
    CList* m_executedTrades;
    CQueue* m_pendingOrders;
    CMap<string, PositionData*> m_positionMap;

public:
    CTradeManager() {
        m_activeSignals = new CArrayObj();
        m_executedTrades = new CList();
        m_pendingOrders = new CQueue();
    }

    ~CTradeManager() {
        delete m_activeSignals;
        delete m_executedTrades;
        delete m_pendingOrders;

        // Cleanup map
        for(int i = m_positionMap.Total() - 1; i >= 0; i--) {
            string key;
            PositionData* pos;
            if(m_positionMap.GetByIndex(i, key, pos)) {
                delete pos;
            }
        }
    }

    // Add new signal
    void AddSignal(string symbol, int direction, double price, double sl, double tp) {
        TradeSignal* signal = new TradeSignal(symbol, direction, price, sl, tp);
        m_activeSignals.Add(signal);
    }

    // Process active signals
    void ProcessSignals() {
        for(int i = m_activeSignals.Total() - 1; i >= 0; i--) {
            TradeSignal* signal = m_activeSignals.At(i);
            if(ExecuteSignal(signal)) {
                // Move to executed trades
                m_executedTrades.Add(m_activeSignals.Detach(i));
            }
        }
    }

    // Execute signal (simplified)
    bool ExecuteSignal(TradeSignal* signal) {
        // Here you would execute the actual trade
        Print("Executing ", signal.direction == 1 ? "BUY" : "SELL",
              " on ", signal.symbol, " at ", signal.price);

        // Add to position map
        string key = IntegerToString(TimeCurrent());
        m_positionMap.Insert(key, new PositionData(12345, signal.symbol,
                                                   signal.price, 0.1));
        return true;
    }

    // Get position info
    PositionData* GetPosition(string key) {
        PositionData* pos;
        if(m_positionMap.Lookup(key, pos)) {
            return pos;
        }
        return NULL;
    }
};

// Usage example
CTradeManager* tradeManager;

int OnInit() {
    tradeManager = new CTradeManager();
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete tradeManager;
}

void OnTick() {
    // Generate signals (example)
    static datetime lastSignal = 0;
    if(TimeCurrent() - lastSignal > 60) {  // Every minute
        tradeManager.AddSignal(Symbol(), 1, SymbolInfoDouble(Symbol(), SYMBOL_ASK),
                              0, 0);
        lastSignal = TimeCurrent();
    }

    // Process signals
    tradeManager.ProcessSignals();
}
```

## Best Practices

1. **Choose the right structure**: Use arrays for indexed access, lists for frequent insertions/deletions, maps for key lookups
2. **Preallocate memory**: Reserve space when you know the expected size
3. **Clean up properly**: Always delete objects in object arrays
4. **Use native arrays** when possible for better performance
5. **Consider thread safety**: MQL5 is single-threaded, but consider access patterns
6. **Validate operations**: Check return values and handle errors

## See Also

- [Arrays](array_functions.md) - Array functions reference
- [Object-Oriented Programming](oop.md) - OOP in MQL5
- [Standard Library](https://www.mql5.com/en/docs/standard_library) - Full Standard Library reference
