---
name: mql5-object-functions
description: Complete reference for MQL5 graphical object functions - creation, deletion, property management, and enumeration of chart objects
---

# Object Functions Reference

## Table of Contents
- [Overview](#overview)
- [Important Notes](#important-notes)
- [Function Categories](#function-categories)
  - [Creation Functions](#creation-functions)
  - [Deletion Functions](#deletion-functions)
  - [Search Functions](#search-functions)
  - [Property Get Functions](#property-get-functions)
  - [Property Set Functions](#property-set-functions)
  - [Coordinate Functions](#coordinate-functions)
  - [Enumeration Functions](#enumeration-functions)
  - [Text Rendering Functions](#text-rendering-functions)
- [Complete Function Reference](#complete-function-reference)
- [Object Types](#object-types)
- [Object Properties](#object-properties)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [See Also](#see-also)

---

## Overview

MQL5 object functions allow you to create, modify, and manage graphical objects on charts. These functions are essential for:

- Drawing trend lines, channels, and Fibonacci tools
- Creating labels, text, and visual markers
- Displaying support/resistance levels
- Building custom trading signals
- Creating interactive chart elements

**Key Concept**: Every graphical object must have a **unique name** within one chart (including subwindows).

---

## Important Notes

### Asynchronous Execution

Object functions are **asynchronous** - they don't immediately update the chart visually:

```mql5
// Function calls only add commands to chart event queue
ObjectCreate(0, "MyLine", OBJ_TREND, 0, time1, price1);

// Visual changes appear when chart handles the queue
// Force immediate redraw:
ChartRedraw(0);
```

### Error Handling

Always check function return values:

```mql5
if(!ObjectCreate(0, "MyObject", OBJ_HLINE, 0, 0, price)) {
    Print("ObjectCreate failed: ", GetLastError());
}
```

### Object Name Uniqueness

Object names must be unique within a chart:

```mql5
// Good - unique names
string name1 = "TrendLine_" + IntegerToString(TimeCurrent());
string name2 = "Signal_" + IntegerToString(GetTickCount());

// Bad - duplicate names will fail
ObjectCreate(0, "MyLine", ...);
ObjectCreate(0, "MyLine", ...);  // Fails!
```

---

## Function Categories

### Creation Functions
- `ObjectCreate()` - Create new graphical object

### Deletion Functions
- `ObjectDelete()` - Delete single object
- `ObjectsDeleteAll()` - Delete multiple objects

### Search Functions
- `ObjectFind()` - Find object by name
- `ObjectName()` - Get object name by index

### Property Get Functions
- `ObjectGetDouble()` - Get double property (price, levels)
- `ObjectGetInteger()` - Get integer property (color, width, style)
- `ObjectGetString()` - Get string property (text, font)

### Property Set Functions
- `ObjectSetDouble()` - Set double property
- `ObjectSetInteger()` - Set integer property
- `ObjectSetString()` - Set string property

### Coordinate Functions
- `ObjectMove()` - Move object anchor point
- `ObjectGetValueByTime()` - Get price for given time
- `ObjectGetTimeByValue()` - Get time for given price

### Enumeration Functions
- `ObjectsTotal()` - Get total object count

### Text Rendering Functions
- `TextOut()` - Draw text to resource
- `TextSetFont()` - Set font for text rendering
- `TextGetSize()` - Get text dimensions

---

## Complete Function Reference

### ObjectCreate()

**Purpose**: Create a graphical object of specified type on a chart.

**Syntax**:
```mql5
bool ObjectCreate(
    long chart_id,        // Chart identifier (0 = current chart)
    string name,          // Unique object name
    ENUM_OBJECT type,     // Object type
    int sub_window,       // Chart subwindow index (0 = main)
    datetime time1,       // First anchor point time
    double price1,        // First anchor point price
    datetime time2=0,     // Second anchor point time (optional)
    double price2=0,      // Second anchor point price (optional)
    datetime time3=0,     // Third anchor point time (optional)
    double price3=0       // Third anchor point price (optional)
);
```

**Return Value**: `true` if successful, `false` otherwise.

**Example**:
```mql5
// Create a horizontal line
if(ObjectCreate(0, "SupportLevel", OBJ_HLINE, 0, 0, 1.2500)) {
    ObjectSetInteger(0, "SupportLevel", OBJPROP_COLOR, clrRed);
    ObjectSetInteger(0, "SupportLevel", OBJPROP_STYLE, STYLE_SOLID);
    ObjectSetInteger(0, "SupportLevel", OBJPROP_WIDTH, 2);
    ChartRedraw(0);
}
```

---

### ObjectDelete()

**Purpose**: Delete a single object from a chart.

**Syntax**:
```mql5
bool ObjectDelete(
    long chart_id,        // Chart identifier
    string name           // Object name
);
```

**Return Value**: `true` if successful, `false` otherwise.

**Example**:
```mql5
// Delete specific object
if(ObjectDelete(0, "MyTrendLine")) {
    ChartRedraw(0);
}
```

---

### ObjectsDeleteAll()

**Purpose**: Delete all objects from a chart or subwindow.

**Syntax**:
```mql5
int ObjectsDeleteAll(
    long chart_id,           // Chart identifier
    int sub_window=-1,       // Subwindow (-1 = all, 0 = main)
    int object_type=-1       // Object type (-1 = all)
);
```

**Return Value**: Number of deleted objects.

**Example**:
```mql5
// Delete all objects from current chart
ObjectsDeleteAll(0, -1, -1);

// Delete only horizontal lines
ObjectsDeleteAll(0, 0, OBJ_HLINE);

// Delete all objects from subwindow 1
ObjectsDeleteAll(0, 1, -1);
```

---

### ObjectFind()

**Purpose**: Search for an object by name in a specified chart.

**Syntax**:
```mql5
int ObjectFind(
    long chart_id,        // Chart identifier
    string name           // Object name
);
```

**Return Value**: Subwindow index if found, `-1` if not found.

**Example**:
```mql5
// Check if object exists
if(ObjectFind(0, "MyObject") >= 0) {
    Print("Object exists in subwindow: ", ObjectFind(0, "MyObject"));
} else {
    Print("Object not found");
}
```

---

### ObjectName()

**Purpose**: Get object name by its index in the objects list.

**Syntax**:
```mql5
string ObjectName(
    long chart_id,        // Chart identifier
    int index             // Object index (0 to ObjectsTotal()-1)
);
```

**Return Value**: Object name or empty string if index is invalid.

**Example**:
```mql5
// List all objects
int total = ObjectsTotal(0);
for(int i = 0; i < total; i++) {
    string name = ObjectName(0, i);
    Print("Object ", i, ": ", name);
}
```

---

### ObjectGetDouble()

**Purpose**: Get the value of a double property (price, level values).

**Syntax**:
```mql5
double ObjectGetDouble(
    long chart_id,                    // Chart identifier
    string name,                      // Object name
    ENUM_OBJECT_PROPERTY_DOUBLE prop_id,  // Property identifier
    int modifier=0                    // Property modifier (for levels)
);
```

**Return Value**: Property value or `0.0` on error.

**Common Properties**:
- `OBJPROP_PRICE` - Anchor point price
- `OBJPROP_LEVELVALUE` - Level value (for Fibonacci, etc.)

**Example**:
```mql5
// Get horizontal line price
double price = ObjectGetDouble(0, "MyHLine", OBJPROP_PRICE);
Print("Line price: ", price);

// Get Fibonacci level value
double level = ObjectGetDouble(0, "MyFibo", OBJPROP_LEVELVALUE, 1);
```

---

### ObjectGetInteger()

**Purpose**: Get the value of an integer property (color, width, style, time).

**Syntax**:
```mql5
long ObjectGetInteger(
    long chart_id,                     // Chart identifier
    string name,                       // Object name
    ENUM_OBJECT_PROPERTY_INTEGER prop_id, // Property identifier
    int modifier=0                     // Property modifier
);
```

**Return Value**: Property value or `0` on error.

**Common Properties**:
- `OBJPROP_COLOR` - Object color
- `OBJPROP_STYLE` - Line style
- `OBJPROP_WIDTH` - Line width
- `OBJPROP_TIME` - Anchor point time
- `OBJPROP_SELECTABLE` - Object can be selected
- `OBJPROP_SELECTED` - Object is selected
- `OBJPROP_VISIBLE` - Object visibility
- `OBJPROP_BACK` - Background object
- `OBJPROP_TIMEFRAMES` - Visible timeframes
- `OBJPROP_TYPE` - Object type

**Example**:
```mql5
// Get object color
color objColor = (color)ObjectGetInteger(0, "MyObject", OBJPROP_COLOR);

// Get line width
int width = (int)ObjectGetInteger(0, "MyObject", OBJPROP_WIDTH);

// Check if object is selected
bool selected = (bool)ObjectGetInteger(0, "MyObject", OBJPROP_SELECTED);
```

---

### ObjectGetString()

**Purpose**: Get the value of a string property (text, description, font).

**Syntax**:
```mql5
string ObjectGetString(
    long chart_id,                     // Chart identifier
    string name,                       // Object name
    ENUM_OBJECT_PROPERTY_STRING prop_id, // Property identifier
    int modifier=0                     // Property modifier
);
```

**Return Value**: Property value or empty string on error.

**Common Properties**:
- `OBJPROP_TEXT` - Object text (labels, text objects)
- `OBJPROP_TOOLTIP` - Tooltip text
- `OBJPROP_FONT` - Font name
- `OBJPROP_NAME` - Object name

**Example**:
```mql5
// Get text from text object
string text = ObjectGetString(0, "MyLabel", OBJPROP_TEXT);

// Get font name
string font = ObjectGetString(0, "MyLabel", OBJPROP_FONT);
```

---

### ObjectSetDouble()

**Purpose**: Set the value of a double property.

**Syntax**:
```mql5
bool ObjectSetDouble(
    long chart_id,                    // Chart identifier
    string name,                      // Object name
    ENUM_OBJECT_PROPERTY_DOUBLE prop_id,  // Property identifier
    double value,                     // Property value
    int modifier=0                    // Property modifier
);
```

**Return Value**: `true` if successful, `false` otherwise.

**Example**:
```mql5
// Move horizontal line to new price
ObjectSetDouble(0, "MyHLine", OBJPROP_PRICE, 1.3000);

// Set Fibonacci level value
ObjectSetDouble(0, "MyFibo", OBJPROP_LEVELVALUE, 1, 0.382);
```

---

### ObjectSetInteger()

**Purpose**: Set the value of an integer property.

**Syntax**:
```mql5
bool ObjectSetInteger(
    long chart_id,                     // Chart identifier
    string name,                       // Object name
    ENUM_OBJECT_PROPERTY_INTEGER prop_id, // Property identifier
    long value,                        // Property value
    int modifier=0                     // Property modifier
);
```

**Return Value**: `true` if successful, `false` otherwise.

**Example**:
```mql5
// Set object color
ObjectSetInteger(0, "MyLine", OBJPROP_COLOR, clrBlue);

// Set line style
ObjectSetInteger(0, "MyLine", OBJPROP_STYLE, STYLE_DASH);

// Set line width
ObjectSetInteger(0, "MyLine", OBJPROP_WIDTH, 3);

// Make object background (behind price bars)
ObjectSetInteger(0, "MyLine", OBJPROP_BACK, true);

// Make object selectable
ObjectSetInteger(0, "MyLine", OBJPROP_SELECTABLE, true);
```

---

### ObjectSetString()

**Purpose**: Set the value of a string property.

**Syntax**:
```mql5
bool ObjectSetString(
    long chart_id,                     // Chart identifier
    string name,                       // Object name
    ENUM_OBJECT_PROPERTY_STRING prop_id, // Property identifier
    string value,                      // Property value
    int modifier=0                     // Property modifier
);
```

**Return Value**: `true` if successful, `false` otherwise.

**Example**:
```mql5
// Set text label
ObjectSetString(0, "MyLabel", OBJPROP_TEXT, "Price: " + DoubleToString(Bid, 5));

// Set font
ObjectSetString(0, "MyLabel", OBJPROP_FONT, "Arial");

// Set tooltip
ObjectSetString(0, "MyObject", OBJPROP_TOOLTIP, "Click me!");
```

---

### ObjectMove()

**Purpose**: Change coordinates of an object anchor point.

**Syntax**:
```mql5
bool ObjectMove(
    long chart_id,        // Chart identifier
    string name,          // Object name
    int point_num,        // Anchor point index (0, 1, 2)
    datetime time,        // New time coordinate
    double price          // New price coordinate
);
```

**Return Value**: `true` if successful, `false` otherwise.

**Example**:
```mql5
// Move first anchor point of trend line
ObjectMove(0, "MyTrend", 0, newTime, newPrice);

// Move second anchor point
ObjectMove(0, "MyTrend", 1, newTime2, newPrice2);

// Update horizontal line position (only price matters)
ObjectMove(0, "MyHLine", 0, 0, newPrice);
```

---

### ObjectGetValueByTime()

**Purpose**: Get price value for a given time on an object (trend lines, channels, etc.).

**Syntax**:
```mql5
double ObjectGetValueByTime(
    long chart_id,        // Chart identifier
    string name,          // Object name
    datetime time,        // Time to get price for
    int line_id=0         // Line index (for channels)
);
```

**Return Value**: Price value or `0.0` on error.

**Example**:
```mql5
// Get price where trend line intersects current time
double price = ObjectGetValueByTime(0, "MyTrend", TimeCurrent());

// Check if current price is above/below trend line
if(Bid > ObjectGetValueByTime(0, "MyTrend", TimeCurrent())) {
    Print("Price above trend line");
}
```

---

### ObjectGetTimeByValue()

**Purpose**: Get time value for a given price on an object.

**Syntax**:
```mql5
datetime ObjectGetTimeByValue(
    long chart_id,        // Chart identifier
    string name,          // Object name
    double price,         // Price to get time for
    int line_id=0         // Line index (for channels)
);
```

**Return Value**: Time value or `0` on error.

**Example**:
```mql5
// Find when horizontal line will be hit
datetime hitTime = ObjectGetTimeByValue(0, "MyHLine", TakeProfit);
```

---

### ObjectsTotal()

**Purpose**: Get the total number of objects on a chart.

**Syntax**:
```mql5
int ObjectsTotal(
    long chart_id=0,      // Chart identifier (0 = current)
    int sub_window=-1,    // Subwindow (-1 = all, 0 = main)
    int type=-1           // Object type (-1 = all)
);
```

**Return Value**: Number of objects.

**Example**:
```mql5
// Count all objects
int total = ObjectsTotal(0);

// Count only horizontal lines
int hlines = ObjectsTotal(0, 0, OBJ_HLINE);

// Count objects in subwindow 1
int indicatorObjects = ObjectsTotal(0, 1, -1);
```

---

### TextOut()

**Purpose**: Draw text to a custom array (resource) for graphical resource creation.

**Syntax**:
```mql5
bool TextOut(
    const string text,      // Text to output
    uint x,                 // X coordinate
    uint y,                 // Y coordinate
    uint &data[],           // Array to receive pixel data
    uint width,             // Image width
    uint height,            // Image height
    uint color_offset,      // Color offset in array
    ENUM_COLOR_FORMAT color_format  // Color format
);
```

---

### TextSetFont()

**Purpose**: Set font for text rendering operations.

**Syntax**:
```mql5
bool TextSetFont(
    const string name,      // Font name (NULL = Arial)
    uint size,              // Font size
    uint flags=0,           // Combination of flags
    int orientation=0       // Text angle
);
```

**Example**:
```mql5
// Set 20pt Arial bold
TextSetFont("Arial", 20, FW_BOLD);
```

---

### TextGetSize()

**Purpose**: Get the width and height of text string with current font settings.

**Syntax**:
```mql5
bool TextGetSize(
    const string text,      // Text string
    uint &width[],          // Array to receive width and height
    uint &height[]          // Array to receive width and height
);
```

**Example**:
```mql5
uint width, height;
TextGetSize("Hello World", width, height);
Print("Text size: ", width, " x ", height);
```

---

## Object Types

```mql5
enum ENUM_OBJECT {
    OBJ_VLINE = 0,          // Vertical line
    OBJ_HLINE = 1,          // Horizontal line
    OBJ_TREND = 2,          // Trend line
    OBJ_TRENDBYANGLE = 3,   // Trend by angle
    OBJ_STDDEVCHANNEL = 4,  // Standard deviation channel
    OBJ_REGRESSION = 5,     // Linear regression channel
    OBJ_CHANNEL = 6,        // Equidistant channel
    OBJ_STDDEVCHANNEL = 7,  // Standard deviation channel
    OBJ_GANNLINE = 8,       // Gann line
    OBJ_GANNFAN = 9,        // Gann fan
    OBJ_GANNGRID = 10,      // Gann grid
    OBJ_FIBO = 11,          // Fibonacci retracement
    OBJ_FIBOTIMES = 12,     // Fibonacci time zones
    OBJ_FIBOFAN = 13,       // Fibonacci fan
    OBJ_FIBOARC = 14,       // Fibonacci arc
    OBJ_EXPANSION = 15,     // Fibonacci expansion
    OBJ_FIBOCHANNEL = 16,   // Fibonacci channel
    OBJ_ELLIOTWAVE5 = 17,   // Elliott wave (5 waves)
    OBJ_ELLIOTWAVE3 = 18,   // Elliott wave (3 waves)
    OBJ_RECTANGLE = 19,     // Rectangle
    OBJ_TRIANGLE = 20,      // Triangle
    OBJ_ELLIPSE = 21,       // Ellipse
    OBJ_PITCHFORK = 22,     // Andrews pitchfork
    OBJ_CYCLES = 23,        // Cycles
    OBJ_TEXT = 24,          // Text object
    OBJ_LABEL = 25,         // Text label
    OBJ_BUTTON = 26,        // Button
    OBJ_CHART = 27,         // Chart object
    OBJ_BITMAP = 28,        // Bitmap object
    OBJ_BITMAP_LABEL = 29,  // Bitmap label
    OBJ_EDIT = 30,          // Edit object
    OBJ_EVENT = 31,         // Event object (horizontal line for events)
    OBJ_RECTANGLE_LABEL = 32, // Rectangle label
    OBJ_ARROW = 33,         // Arrow (signal)
    OBJ_LEVELS = 34,        // Trading levels (horizontal lines)
    OBJ_THUMB = 35,         // Thumb (file)
    OBJ_POLYLINE = 36,      // Polyline
    OBJ_BALANCE = 37,       // Balance line
    OBJ_ZIGZAG = 38         // Zigzag
};
```

---

## Object Properties

### Integer Properties

```mql5
enum ENUM_OBJECT_PROPERTY_INTEGER {
    OBJPROP_WIDTH = 1,          // Line width (1-5)
    OBJPROP_COLOR = 2,          // Object color
    OBJPROP_BORDER_COLOR = 3,   // Border color for OBJ_EDIT, OBJ_BUTTON
    OBJPROP_STYLE = 4,          // Line style
    OBJPROP_TIME = 5,           // Anchor point time
    OBJPROP_FILL = 6,           // Fill object (for rectangles, etc.)
    OBJPROP_BACK = 7,           // Background object
    OBJPROP_SELECTABLE = 8,     // Object can be selected
    OBJPROP_SELECTED = 9,       // Object is selected
    OBJPROP_READONLY = 10,      // Read-only for OBJ_EDIT
    OBJPROP_LEVELS = 11,        // Number of levels (Fibonacci, etc.)
    OBJPROP_LEVELCOLOR = 12,    // Level color
    OBJPROP_LEVELSTYLE = 13,    // Level style
    OBJPROP_LEVELWIDTH = 14,    // Level width
    OBJPROP_TIMEFRAMES = 15,    // Visible timeframes
    OBJPROP_NINEPLANETS = 16,   // Nine planets (deprecated)
    OBJPROP_ELLIPSE = 17,       // Show ellipse for fibo arcs
    OBJPROP_CORNER = 18,        // Anchor corner for labels
    OBJPROP_XDISTANCE = 19,     // X distance from corner
    OBJPROP_YDISTANCE = 20,     // Y distance from corner
    OBJPROP_FONTSIZE = 21,      // Font size
    OBJPROP_STATE = 22,         // Button state (pressed/normal)
    OBJPROP_BGCOLOR = 23,       // Background color for OBJ_EDIT, OBJ_BUTTON
    OBJPROP_CHART_ID = 24,      // Chart ID for OBJ_CHART
    OBJPROP_XSIZE = 25,         // Object width (pixels)
    OBJPROP_YSIZE = 26,         // Object height (pixels)
    OBJPROP_XOFFSET = 27,       // X offset for bitmap
    OBJPROP_YOFFSET = 28,       // Y offset for bitmap
    OBJPROP_PERIOD = 29,        // Chart period for OBJ_CHART
    OBJPROP_DATE_SCALE = 30,    // Show date scale for OBJ_CHART
    OBJPROP_PRICE_SCALE = 31,   // Show price scale for OBJ_CHART
    OBJPROP_CHART_SCALE = 32,   // Chart scale for OBJ_CHART
    OBJPROP_BOLD = 33,          // Bold font
    OBJPROP_RAY_RIGHT = 34,     // Ray extends to the right
    OBJPROP_RAY_LEFT = 35,      // Ray extends to the left
    OBJPROP_ELLIPSE_POINTS = 36 // Ellipse points for OBJ_ELLIPSE
};
```

### Double Properties

```mql5
enum ENUM_OBJECT_PROPERTY_DOUBLE {
    OBJPROP_PRICE = 1,          // Anchor point price
    OBJPROP_LEVELVALUE = 2,     // Level value (Fibonacci, etc.)
    OBJPROP_SCALE = 3,          // Scale (for OBJ_TRENDBYANGLE)
    OBJPROP_ANGLE = 4,          // Angle (for OBJ_TRENDBYANGLE)
    OBJPROP_DEVIATION = 5       // Deviation (for channels)
};
```

### String Properties

```mql5
enum ENUM_OBJECT_PROPERTY_STRING {
    OBJPROP_NAME = 0,           // Object name
    OBJPROP_TEXT = 1,           // Object text (description)
    OBJPROP_TOOLTIP = 2,        // Tooltip text
    OBJPROP_LEVELTEXT = 3,      // Level description text
    OBJPROP_FONT = 4,           // Font name
    OBJPROP_BMPFILE = 5,        // BMP file name for bitmap
    OBJPROP_SYMBOL = 6          // Symbol for OBJ_CHART
};
```

---

## Practical Examples

### Example 1: Create Support/Resistance Lines

```mql5
//+------------------------------------------------------------------+
//| Create horizontal support and resistance lines                    |
//+------------------------------------------------------------------+
void CreateSupportResistance(double support, double resistance) {
    // Create support line
    if(ObjectCreate(0, "Support", OBJ_HLINE, 0, 0, support)) {
        ObjectSetInteger(0, "Support", OBJPROP_COLOR, clrGreen);
        ObjectSetInteger(0, "Support", OBJPROP_STYLE, STYLE_SOLID);
        ObjectSetInteger(0, "Support", OBJPROP_WIDTH, 2);
        ObjectSetString(0, "Support", OBJPROP_TEXT, "Support: " + DoubleToString(support, 5));
    }

    // Create resistance line
    if(ObjectCreate(0, "Resistance", OBJ_HLINE, 0, 0, resistance)) {
        ObjectSetInteger(0, "Resistance", OBJPROP_COLOR, clrRed);
        ObjectSetInteger(0, "Resistance", OBJPROP_STYLE, STYLE_SOLID);
        ObjectSetInteger(0, "Resistance", OBJPROP_WIDTH, 2);
        ObjectSetString(0, "Resistance", OBJPROP_TEXT, "Resistance: " + DoubleToString(resistance, 5));
    }

    ChartRedraw(0);
}

// Usage in OnTick():
void OnTick() {
    double support = iLow(_Symbol, PERIOD_D1, 1);
    double resistance = iHigh(_Symbol, PERIOD_D1, 1);

    CreateSupportResistance(support, resistance);
}
```

### Example 2: Draw Trend Line

```mql5
//+------------------------------------------------------------------+
//| Draw trend line connecting two points                             |
//+------------------------------------------------------------------+
void DrawTrendLine(string name, datetime time1, double price1,
                   datetime time2, double price2, color clr) {
    // Delete if already exists
    if(ObjectFind(0, name) >= 0) {
        ObjectDelete(0, name);
    }

    // Create trend line
    if(ObjectCreate(0, name, OBJ_TREND, 0, time1, price1, time2, price2)) {
        ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
        ObjectSetInteger(0, name, OBJPROP_WIDTH, 2);
        ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
        ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, true);
        ObjectSetInteger(0, name, OBJPROP_BACK, true);
        ChartRedraw(0);
    }
}

// Usage:
void OnTick() {
    // Find last two swing lows
    double low1 = iLow(_Symbol, PERIOD_H1, 5);
    double low2 = iLow(_Symbol, PERIOD_H1, 15);
    datetime time1 = iTime(_Symbol, PERIOD_H1, 5);
    datetime time2 = iTime(_Symbol, PERIOD_H1, 15);

    DrawTrendLine("TrendLine", time2, low2, time1, low1, clrBlue);
}
```

### Example 3: Create Price Label

```mql5
//+------------------------------------------------------------------+
//| Create text label showing current price                           |
//+------------------------------------------------------------------+
void CreatePriceLabel() {
    if(ObjectFind(0, "PriceLabel") < 0) {
        ObjectCreate(0, "PriceLabel", OBJ_TEXT, 0, TimeCurrent(), Bid);
        ObjectSetString(0, "PriceLabel", OBJPROP_TEXT, "Price: " + DoubleToString(Bid, 5));
        ObjectSetInteger(0, "PriceLabel", OBJPROP_COLOR, clrWhite);
        ObjectSetInteger(0, "PriceLabel", OBJPROP_FONTSIZE, 10);
        ObjectSetString(0, "PriceLabel", OBJPROP_FONT, "Arial");
    } else {
        // Update existing label
        ObjectMove(0, "PriceLabel", 0, TimeCurrent(), Bid);
        ObjectSetString(0, "PriceLabel", OBJPROP_TEXT, "Price: " + DoubleToString(Bid, 5));
    }
    ChartRedraw(0);
}
```

### Example 4: Fibonacci Retracement

```mql5
//+------------------------------------------------------------------+
//| Create Fibonacci retracement levels                               |
//+------------------------------------------------------------------+
void CreateFibonacci(datetime time1, double price1,
                     datetime time2, double price2) {
    string name = "Fibo_" + IntegerToString(TimeCurrent());

    if(ObjectCreate(0, name, OBJ_FIBO, 0, time1, price1, time2, price2)) {
        ObjectSetInteger(0, name, OBJPROP_COLOR, clrGoldenrod);
        ObjectSetInteger(0, name, OBJPROP_LEVELS, 9);
        ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, clrSilver);
        ObjectSetInteger(0, name, OBJPROP_LEVELSTYLE, STYLE_DOT);
        ObjectSetInteger(0, name, OBJPROP_LEVELWIDTH, 1);

        // Set Fibonacci levels
        double levels[] = {0.0, 0.236, 0.382, 0.5, 0.618, 0.764, 1.0, 1.618, 2.618};
        string names[] = {"0%", "23.6%", "38.2%", "50%", "61.8%", "76.4%", "100%", "161.8%", "261.8%"};

        for(int i = 0; i < 9; i++) {
            ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, i, levels[i]);
            ObjectSetString(0, name, OBJPROP_LEVELTEXT, i, names[i]);
        }
    }
    ChartRedraw(0);
}
```

### Example 5: Clean Up Objects on Deinit

```mql5
//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
    // Delete all objects created by this EA
    ObjectsDeleteAll(0, 0, -1);

    // Or delete only objects with specific prefix
    int total = ObjectsTotal(0);
    for(int i = total - 1; i >= 0; i--) {
        string name = ObjectName(0, i);
        if(StringFind(name, "MyEA_") == 0) {
            ObjectDelete(0, name);
        }
    }

    ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Create objects with unique prefix                                 |
//+------------------------------------------------------------------+
void CreateObject(string suffix) {
    string name = "MyEA_" + suffix;
    // Create object...
}
```

### Example 6: Check Price Relative to Trend Line

```mql5
//+------------------------------------------------------------------+
//| Check if price breaks trend line                                  |
//+------------------------------------------------------------------+
bool CheckTrendLineBreak(string lineName) {
    // Find the trend line
    if(ObjectFind(0, lineName) < 0) {
        return false;
    }

    // Get line price at current time
    double linePrice = ObjectGetValueByTime(0, lineName, TimeCurrent());

    // Check if price crossed the line
    if(linePrice > 0) {
        if(Bid > linePrice) {
            Print("Price above trend line at ", linePrice);
            return true;
        } else {
            Print("Price below trend line at ", linePrice);
            return false;
        }
    }

    return false;
}
```

### Example 7: Create Rectangle Zone

```mql5
//+------------------------------------------------------------------+
//| Create a rectangular zone                                        |
//+------------------------------------------------------------------+
void CreateZone(string name, datetime time1, double price1,
                datetime time2, double price2, color clr, bool fill = true) {
    // Delete if exists
    if(ObjectFind(0, name) >= 0) {
        ObjectDelete(0, name);
    }

    // Create rectangle
    if(ObjectCreate(0, name, OBJ_RECTANGLE, 0, time1, price1, time2, price2)) {
        ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
        ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
        ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
        ObjectSetInteger(0, name, OBJPROP_FILL, fill);
        ObjectSetInteger(0, name, OBJPROP_BACK, true);
        ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
        ChartRedraw(0);
    }
}

// Usage: Create consolidation zone
void OnTick() {
    datetime start = iTime(_Symbol, PERIOD_H1, 20);
    datetime end = TimeCurrent();
    double high = iHigh(_Symbol, PERIOD_H1, iHighest(_Symbol, PERIOD_H1, MODE_HIGH, 20, 1));
    double low = iLow(_Symbol, PERIOD_H1, iLowest(_Symbol, PERIOD_H1, MODE_LOW, 20, 1));

    CreateZone("ConsolidationZone", start, high, end, low, clrCoral, true);
}
```

### Example 8: List All Objects

```mql5
//+------------------------------------------------------------------+
//| List all objects on chart with properties                         |
//+------------------------------------------------------------------+
void ListAllObjects() {
    int total = ObjectsTotal(0);

    Print("Total objects: ", total);

    for(int i = 0; i < total; i++) {
        string name = ObjectName(0, i);
        int type = (int)ObjectGetInteger(0, name, OBJPROP_TYPE);
        color clr = (color)ObjectGetInteger(0, name, OBJPROP_COLOR);
        int width = (int)ObjectGetInteger(0, name, OBJPROP_WIDTH);

        PrintFormat("Object %d: %s, Type=%d, Color=%d, Width=%d",
                    i, name, type, clr, width);
    }
}
```

---

## Best Practices

### 1. Use Descriptive Object Names

```mql5
// Good - descriptive and unique
string name = "TrendLine_" + _Symbol + "_" + IntegerToString(TimeCurrent());
string support = "Support_" + PeriodToString() + "_" + DoubleToString(price, 5);

// Bad - non-descriptive
ObjectCreate(0, "line1", ...);
ObjectCreate(0, "line2", ...);
```

### 2. Check Object Existence Before Creation

```mql5
// Always check if object exists before creating
string name = "MyObject";
if(ObjectFind(0, name) < 0) {
    if(!ObjectCreate(0, name, OBJ_HLINE, 0, 0, price)) {
        Print("Failed to create object: ", GetLastError());
        return;
    }
}
```

### 3. Always Call ChartRedraw() After Modifications

```mql5
// Create or modify objects
ObjectSetDouble(0, "MyLine", OBJPROP_PRICE, newPrice);
ObjectSetInteger(0, "MyLine", OBJPROP_COLOR, clrRed);

// Force immediate visual update
ChartRedraw(0);
```

### 4. Clean Up Objects Properly

```mql5
// In OnDeinit(), always clean up
void OnDeinit(const int reason) {
    // Method 1: Delete all objects (risky)
    // ObjectsDeleteAll(0);

    // Method 2: Delete only your objects (recommended)
    int total = ObjectsTotal(0);
    for(int i = total - 1; i >= 0; i--) {
        string name = ObjectName(0, i);
        if(StringFind(name, "MyEA_") == 0) {
            ObjectDelete(0, name);
        }
    }

    ChartRedraw(0);
}
```

### 5. Use Object Prefixes for Organization

```mql5
// Use prefix to group objects by EA/indicator
#define PREFIX "MyEA_"

string CreateObjectName(string suffix) {
    return PREFIX + suffix + "_" + IntegerToString(GetTickCount());
}

// Usage
string trendLine = CreateObjectName("Trend");
string support = CreateObjectName("Support");
```

### 6. Handle Errors Gracefully

```mql5
bool CreateSafeObject(string name, ENUM_OBJECT type, ...) {
    if(ObjectFind(0, name) >= 0) {
        Print("Object already exists: ", name);
        return false;
    }

    if(!ObjectCreate(0, name, type, ...)) {
        int error = GetLastError();
        Print("Failed to create object ", name, ", error: ", error);
        return false;
    }

    return true;
}
```

### 7. Set Object Properties Immediately After Creation

```mql5
// Chain property setting for clarity
if(ObjectCreate(0, "MyLine", OBJ_TREND, 0, t1, p1, t2, p2)) {
    ObjectSetInteger(0, "MyLine", OBJPROP_COLOR, clrBlue);
    ObjectSetInteger(0, "MyLine", OBJPROP_WIDTH, 2);
    ObjectSetInteger(0, "MyLine", OBJPROP_STYLE, STYLE_SOLID);
    ObjectSetInteger(0, "MyLine", OBJPROP_RAY_RIGHT, true);
    ObjectSetInteger(0, "MyLine", OBJPROP_BACK, false);
    ObjectSetInteger(0, "MyLine", OBJPROP_SELECTABLE, true);
    ChartRedraw(0);
}
```

### 8. Avoid Excessive Object Creation

```mql5
// Bad - creates new object every tick
void OnTick() {
    ObjectCreate(0, "PriceLine", OBJ_HLINE, 0, 0, Bid);
    // Creates duplicate every tick!
}

// Good - create once, update position
void OnInit() {
    ObjectCreate(0, "PriceLine", OBJ_HLINE, 0, 0, Bid);
}

void OnTick() {
    ObjectSetDouble(0, "PriceLine", OBJPROP_PRICE, Bid);
    ChartRedraw(0);
}
```

### 9. Use Helper Functions for Common Operations

```mql5
// Helper function to set line style
void SetLineStyle(string name, color clr, int width = 1, ENUM_LINE_STYLE style = STYLE_SOLID) {
    ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
    ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
    ObjectSetInteger(0, name, OBJPROP_STYLE, style);
}

// Usage
SetLineStyle("MyTrend", clrBlue, 2, STYLE_DASH);
```

### 10. Document Object-Purpose Relationships

```mql5
/*
 * Object Naming Convention:
 * - Prefix: "MyEA_"
 * - Trend lines: "MyEA_Trend_<direction>_<timestamp>"
 * - Support/Resistance: "MyEA_SR_<level>_<price>"
 * - Zones: "MyEA_Zone_<type>_<timestamp>"
 * - Signals: "MyEA_Signal_<type>_<timestamp>"
 */
```

---

## See Also

- [Objects Reference](/Users/dm-hoang-duc-trung.nguyen/Documents/anatalab/mql5/.claude/skills/mql5/references/objects.md) - Complete object types and properties
- [Chart Operations](/Users/dm-hoang-duc-trung.nguyen/Documents/anatalab/mql5/.claude/skills/mql5/references/chart_operations.md) - Chart functions and operations
- [Trading Functions](/Users/dm-hoang-duc-trung.nguyen/Documents/anatalab/mql5/.claude/skills/mql5/references/trading_functions.md) - Order and position management
- [Indicators](/Users/dm-hoang-duc-trung.nguyen/Documents/anatalab/mql5/.claude/skills/mql5/references/indicators.md) - Technical indicator functions

---

## External Resources

**Sources:**
- [MQL5 Object Functions Documentation](https://www.mql5.com/en/docs/objects)
- [ObjectCreate Function](https://www.mql5.com/en/docs/objects/objectcreate)
- [ObjectDelete Function](https://www.mql5.com/en/docs/objects/objectdelete)
- [ObjectFind Function](https://www.mql5.com/en/docs/objects/objectfind)
- [ObjectGetDouble Function](https://www.mql5.com/en/docs/objects/objectgetdouble)
- [ObjectGetInteger Function](https://www.mql5.com/en/docs/objects/objectgetinteger)
- [ObjectGetString Function](https://www.mql5.com/en/docs/objects/objectgetstring)
- [ObjectSetDouble Function](https://www.mql5.com/en/docs/objects/objectsetdouble)
- [ObjectSetInteger Function](https://www.mql5.com/en/docs/objects/objectsetinteger)
- [ObjectSetString Function](https://www.mql5.com/en/docs/objects/objectsetstring)
- [ObjectMove Function](https://www.mql5.com/en/docs/objects/objectmove)
- [ObjectsDeleteAll Function](https://www.mql5.com/en/docs/objects/objectsdeleteall)
- [ObjectsTotal Function](https://www.mql5.com/en/docs/objects/objectstotal)
- [ObjectName Function](https://www.mql5.com/en/docs/objects/objectname)
- [ObjectGetValueByTime Function](https://www.mql5.com/en/docs/objects/objectgetvaluebytime)
- [ObjectGetTimeByValue Function](https://www.mql5.com/en/docs/objects/objectgettimebyvalue)
- [ChartRedraw Function](https://www.mql5.com/en/docs/objects/chartredraw)
