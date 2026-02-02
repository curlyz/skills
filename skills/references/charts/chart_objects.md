# MQL5 Chart Objects Reference

## Overview

MQL5 provides comprehensive functions for creating and manipulating graphical objects on charts. Objects include lines, channels, Fibonacci tools, shapes, text labels, and interactive elements like buttons and input fields.

### Key Concepts

- **Unique Names**: Every object must have a unique name within a chart (including subwindows)
- **Asynchronous Operations**: Object functions send commands to the chart event queue
- **Forced Redraw**: Use `ChartRedraw()` for immediate visual updates
- **Object Types**: 40+ object types defined in `ENUM_OBJECT` enumeration
- **Property Types**: Objects have double, integer, and string properties

## Object Functions Index

| Function | Description |
|----------|-------------|
| `ObjectCreate` | Creates a new object |
| `ObjectDelete` | Deletes a single object |
| `ObjectsDeleteAll` | Deletes all or filtered objects |
| `ObjectFind` | Searches for an object |
| `ObjectName` | Returns object name by index |
| `ObjectsTotal` | Returns total object count |
| `ObjectMove` | Moves object anchor points |
| `ObjectGetDouble` | Gets double property value |
| `ObjectGetInteger` | Gets integer property value |
| `ObjectGetString` | Gets string property value |
| `ObjectSetDouble` | Sets double property value |
| `ObjectSetInteger` | Sets integer property value |
| `ObjectSetString` | Sets string property value |
| `ObjectGetTimeByValue` | Gets time for price value |
| `ObjectGetValueByTime` | Gets price for time value |

---

## Creating Objects

### `ObjectCreate()`

Creates an object with specified type and coordinates.

```cpp
bool ObjectCreate(
    long chart_id,              // Chart identifier (0 = current chart)
    string object_name,         // Unique object name
    ENUM_OBJECT object_type,    // Object type
    int sub_window,             // Subwindow number (0 = main)
    datetime time1,             // First anchor point time
    double price1,              // First anchor point price
    datetime time2=0,           // Second anchor point time
    double price2=0,            // Second anchor point price
    datetime time3=0,           // Third anchor point time
    double price3=0,            // Third anchor point price
    ...                         // Up to 30 anchor points
);
```

**Returns**: true if successful

**Example**: Create a vertical line
```cpp
if(ObjectCreate(0, "MyVLine", OBJ_VLINE, 0, TimeCurrent(), 0)) {
    ObjectSetInteger(0, "MyVLine", OBJPROP_COLOR, clrRed);
    ObjectSetInteger(0, "MyVLine", OBJPROP_WIDTH, 2);
    ChartRedraw();
}
```

**Example**: Create a trend line
```cpp
datetime t1 = D'2025.01.01 00:00';
double p1 = 1.1000;
datetime t2 = D'2025.01.15 00:00';
double p2 = 1.1100;

if(ObjectCreate(0, "TrendLine", OBJ_TREND, 0, t1, p1, t2, p2)) {
    ObjectSetInteger(0, "TrendLine", OBJPROP_COLOR, clrBlue);
    ObjectSetInteger(0, "TrendLine", OBJPROP_WIDTH, 2);
    ObjectSetInteger(0, "TrendLine", OBJPROP_RAY_RIGHT, true);
    ChartRedraw();
}
```

---

## Object Types (ENUM_OBJECT)

### Lines

| Object | Description | Anchor Points |
|--------|-------------|---------------|
| `OBJ_VLINE` | Vertical line | 1 (time) |
| `OBJ_HLINE` | Horizontal line | 1 (price) |
| `OBJ_TREND` | Trend line | 2 |
| `OBJ_TRENDBYANGLE` | Trend by angle | 2 |
| `OBJ_CYCLES` | Cycles | 2 |

### Channels

| Object | Description | Anchor Points |
|--------|-------------|---------------|
| `OBJ_CHANNEL` | Equidistant channel | 3 |
| `OBJ_STDDEVCHANNEL` | Standard deviation channel | 3 |
| `OBJ_REGRESSION` | Regression channel | 3 |
| `OBJ_PITCHFORK` | Andrews pitchfork | 3 |

### Fibonacci Tools

| Object | Description | Anchor Points |
|--------|-------------|---------------|
| `OBJ_FIBO` | Fibonacci retracement | 2 |
| `OBJ_FIBOTIMES` | Fibonacci time zones | 2 |
| `OBJ_FIBOFAN` | Fibonacci fan | 2 |
| `OBJ_FIBOARC` | Fibonacci arcs | 2 |
| `OBJ_EXPANSION` | Fibonacci expansion | 3 |
| `OBJ_FIBOCHANNEL` | Fibonacci channel | 3 |

### Geometric Shapes

| Object | Description | Anchor Points |
|--------|-------------|---------------|
| `OBJ_RECTANGLE` | Rectangle | 2 |
| `OBJ_TRIANGLE` | Triangle | 3 |
| `OBJ_ELLIPSE` | Ellipse | 2 |
| `OBJ_FANS` | Fan (Gann) | 2 |

### Shapes and Tools

| Object | Description | Anchor Points |
|--------|-------------|---------------|
| `OBJ_ARROW` | Arrow | 1 |
| `OBJ_TEXT` | Text | 1 |
| `OBJ_LABEL` | Text label | 0 (pixel coords) |
| `OBJ_BUTTON` | Button | 0 (pixel coords) |
| `OBJ_CHART` | Chart object | 0 (pixel coords) |
| `OBJ_BITMAP` | Bitmap | 1 |
| `OBJ_BITMAP_LABEL` | Bitmap label | 0 (pixel coords) |
| `OBJ_EDIT` | Edit object | 0 (pixel coords) |
| `OBJ_RECTANGLE_LABEL` | Rectangle label (background) | 0 (pixel coords) |

### Gann and Elliott Tools

| Object | Description | Anchor Points |
|--------|-------------|---------------|
| `OBJ_GANNLINE` | Gann line | 2 |
| `OBJ_GANNGRID` | Gann grid | 2 |
| `OBJ_GANNFAN` | Gann fan | 2 |
| `OBJ_ELLIOTWAVE5` | Elliott wave (5) | 5 |
| `OBJ_ELLIOTWAVE3` | Elliott wave (3) | 3 |

---

## Object Properties

### Property Identifiers

#### Integer Properties (ENUM_OBJECT_PROPERTY_INTEGER)

| Property | Description |
|----------|-------------|
| `OBJPROP_SELECTABLE` | Object can be selected |
| `OBJPROP_SELECTED` | Object is selected |
| `OBJPROP_TIME` | Anchor point time |
| `OBJPROP_COLOR` | Object color |
| `OBJPROP_STYLE` | Line style |
| `OBJPROP_WIDTH` | Line width |
| `OBJPROP_FILL` | Fill object (true/false) |
| `OBJPROP_BACK` | Background object |
| `OBJPROP_ZORDER` | Z-order (priority) |
| `OBJPROP_ARROWCODE` | Arrow code |
| `OBJPROP_ANGLE` | Angle (degrees) |
| `OBJPROP_COORDINATES` | Number of coordinates |
| `OBJPROP_FONTSIZE` | Font size |
| `OBJPROP_CORNER` | Anchor corner |
| `OBJPROP_ANCHOR` | Anchor type |
| `OBJPROP_XDISTANCE` | X distance (pixels) |
| `OBJPROP_YDISTANCE` | Y distance (pixels) |
| `OBJPROP_XSIZE` | Width (pixels) |
| `OBJPROP_YSIZE` | Height (pixels) |
| `OBJPROP_XOFFSET` | X offset |
| `OBJPROP_YOFFSET` | Y offset |
| `OBJPROP_CODE` | Character code (Wingdings) |
| `OBJPROP_BGCOLOR` | Background color |
| `OBJPROP_BORDER_COLOR` | Border color |
| `OBJPROP_DATE_SCALE` | Date scale visible |
| `OBJPROP_PRICE_SCALE` | Price scale visible |
| `OBJPROP_CHART_SCALE` | Chart scale |
| `OBJPROP_CHART_SYMBOL` | Chart symbol |
| `OBJPROP_CHART_PERIOD` | Chart period |
| `OBJPROP_VISIBLE` | Object visible |
| `OBJPROP_RAY_RIGHT` | Ray extends right |
| `OBJPROP_ELLIPSE` | Ellipse mode |
| `OBJPROP_TOOLTIP` | Tooltip text |
| `OBJPROP_LEVELS` | Number of levels |
| `OBJPROP_LEVELCOLOR` | Level color |
| `OBJPROP_LEVELSTYLE` | Level style |
| `OBJPROP_LEVELWIDTH` | Level width |

#### Double Properties (ENUM_OBJECT_PROPERTY_DOUBLE)

| Property | Description |
|----------|-------------|
| `OBJPROP_PRICE` | Anchor point price |
| `OBJPROP_LEVELVALUE` | Level value |
| `OBJPROP_SCALE` | Scale (Gann tools) |
| `OBJPROP_ANGLE` | Angle (degrees) |

#### String Properties (ENUM_OBJECT_PROPERTY_STRING)

| Property | Description |
|----------|-------------|
| `OBJPROP_NAME` | Object name |
| `OBJPROP_TEXT` | Object text |
| `OBJPROP_FONT` | Font name |
| `OBJPROP_TOOLTIP` | Tooltip text |
| `OBJPROP_LEVELTEXT` | Level description |
| `OBJPROP_BMPFILE` | Bitmap file name |

---

## Getting Object Properties

### `ObjectGetDouble()`

Returns the double value of an object property.

```cpp
// Variant 1: Direct return
double ObjectGetDouble(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_DOUBLE prop_id,
    int prop_modifier=0
);

// Variant 2: Reference parameter
bool ObjectGetDouble(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_DOUBLE prop_id,
    int prop_modifier,
    double& double_var
);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current)
- `object_name`: Object name
- `prop_id`: Property identifier
- `prop_modifier`: Property modifier (for Fibonacci levels, starts from 0)
- `double_var`: Variable to receive value (variant 2)

**Returns**: Property value (variant 1) or true/false (variant 2)

**Note**: Uses **synchronous call** - waits for all queued commands to execute.

### `ObjectGetInteger()`

Returns the integer value of an object property.

```cpp
// Variant 1: Direct return
long ObjectGetInteger(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_INTEGER prop_id,
    int prop_modifier=0
);

// Variant 2: Reference parameter
bool ObjectGetInteger(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_INTEGER prop_id,
    int prop_modifier,
    long& long_var
);
```

**Example**:
```cpp
long chart_id = ChartID();

// Get object color
color objColor = (color)ObjectGetInteger(chart_id, "MyObject", OBJPROP_COLOR);

// Get object creation time
long createTime = 0;
if(ObjectGetInteger(chart_id, "MyObject", OBJPROP_CREATETIME, 0, createTime)) {
    Print("Object created at: ", TimeToString(createTime));
}

// Get object type
ENUM_OBJECT objType = (ENUM_OBJECT)ObjectGetInteger(chart_id, "MyObject", OBJPROP_TYPE);
Print("Object type: ", EnumToString(objType));
```

### `ObjectGetString()`

Returns the string value of an object property.

```cpp
// Variant 1: Direct return
string ObjectGetString(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_STRING prop_id,
    int prop_modifier=0
);

// Variant 2: Reference parameter
bool ObjectGetString(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_STRING prop_id,
    int prop_modifier,
    string& string_var
);
```

**Example**:
```cpp
// Get object text
string text = ObjectGetString(0, "MyLabel", OBJPROP_TEXT);

// Get object font
string font = ObjectGetString(0, "MyLabel", OBJPROP_FONT);

// Get tooltip
string tooltip = ObjectGetString(0, "MyObject", OBJPROP_TOOLTIP);
```

---

## Setting Object Properties

### `ObjectSetDouble()`

Sets a double property value for an object.

```cpp
bool ObjectSetDouble(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_DOUBLE prop_id,
    double value
);
```

**Parameters**:
- `chart_id`: Chart identifier
- `object_name`: Object name
- `prop_id`: Property identifier
- `value`: Property value

**Returns**: true if successful

**Example**:
```cpp
// Set price level
ObjectSetDouble(0, "FiboObject", OBJPROP_PRICE, 0, 1.1000);

// Set Fibonacci level value
ObjectSetDouble(0, "FiboObject", OBJPROP_LEVELVALUE, 0, 0.236);  // 23.6% level
ObjectSetDouble(0, "FiboObject", OBJPROP_LEVELVALUE, 1, 0.382);  // 38.2% level
```

### `ObjectSetInteger()`

Sets an integer property value for an object.

```cpp
bool ObjectSetInteger(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_INTEGER prop_id,
    long value
);

// For properties with modifiers (e.g., Fibonacci levels)
bool ObjectSetInteger(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_INTEGER prop_id,
    int prop_modifier,
    long value
);
```

**Example**:
```cpp
// Set object color
ObjectSetInteger(0, "MyLine", OBJPROP_COLOR, clrRed);

// Set line width
ObjectSetInteger(0, "MyLine", OBJPROP_WIDTH, 3);

// Set line style
ObjectSetInteger(0, "MyLine", OBJPROP_STYLE, STYLE_DASH);

// Enable selection
ObjectSetInteger(0, "MyLine", OBJPROP_SELECTABLE, true);

// Set Z-order (bring to front)
ObjectSetInteger(0, "MyLine", OBJPROP_ZORDER, 100);

// Set Fibonacci level color
ObjectSetInteger(0, "MyFibo", OBJPROP_LEVELCOLOR, 0, clrBlue);
```

### `ObjectSetString()`

Sets a string property value for an object.

```cpp
bool ObjectSetString(
    long chart_id,
    string object_name,
    ENUM_OBJECT_PROPERTY_STRING prop_id,
    string value
);
```

**Example**:
```cpp
// Set text for label
ObjectSetString(0, "MyLabel", OBJPROP_TEXT, "Price Alert");

// Set font
ObjectSetString(0, "MyLabel", OBJPROP_FONT, "Arial");

// Set tooltip
ObjectSetString(0, "MyButton", OBJPROP_TOOLTIP, "Click to execute");

// Set bitmap file
ObjectSetString(0, "MyBitmap", OBJPROP_BMPFILE, "image.bmp");

// Set Fibonacci level description
ObjectSetString(0, "MyFibo", OBJPROP_LEVELTEXT, 0, "23.6% Retracement");
```

---

## Finding Objects

### `ObjectFind()`

Searches for an object by name.

```cpp
int ObjectFind(long chart_id, string object_name);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current)
- `object_name`: Object name to search

**Returns**:
- Subwindow number where object was found (0 = main window)
- Negative number if object not found

**Note**: Uses **synchronous call** - can be time-consuming with many objects.

**Example**:
```cpp
int subwindow = ObjectFind(0, "MyIndicatorLine");
if(subwindow >= 0) {
    Print("Object found in subwindow: ", subwindow);
} else {
    Print("Object not found");
}
```

### `ObjectName()`

Returns the name of an object by its index in the objects list.

```cpp
string ObjectName(long chart_id, int object_index, int sub_window=0);
```

**Parameters**:
- `chart_id`: Chart identifier
- `object_index`: Object index in the list (0 to ObjectsTotal()-1)
- `sub_window`: Subwindow number (-1 = all windows, 0 = main)

**Returns**: Object name or empty string if index is invalid

**Example**: Iterate through all objects
```cpp
int total = ObjectsTotal(0, -1);
for(int i = 0; i < total; i++) {
    string name = ObjectName(0, i, -1);
    Print("Object ", i, ": ", name);
}
```

### `ObjectsTotal()`

Returns the total number of objects.

```cpp
int ObjectsTotal(long chart_id=0, int sub_window=-1, int type=-1);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current)
- `sub_window`: Subwindow number (-1 = all, 0 = main)
- `type`: Object type filter (-1 = all, or ENUM_OBJECT value)

**Returns**: Number of objects

**Example**:
```cpp
// Count all objects
int allObjects = ObjectsTotal();

// Count only horizontal lines
int hlines = ObjectsTotal(0, -1, OBJ_HLINE);

// Count objects in main window only
int mainWindowObjects = ObjectsTotal(0, 0);
```

---

## Deleting Objects

### `ObjectDelete()`

Deletes a single object by name.

```cpp
bool ObjectDelete(long chart_id, string object_name);
```

**Parameters**:
- `chart_id`: Chart identifier
- `object_name`: Name of object to delete

**Returns**: true if successful

**Example**:
```cpp
if(ObjectDelete(0, "TempObject")) {
    Print("Object deleted successfully");
    ChartRedraw();
}
```

### `ObjectsDeleteAll()`

Deletes multiple objects based on filters.

```cpp
int ObjectsDeleteAll(long chart_id=0, int sub_window=-1, int object_type=-1);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current)
- `sub_window`: Subwindow number (-1 = all windows)
- `object_type`: Object type (-1 = all, or ENUM_OBJECT)

**Returns**: Number of deleted objects

**Example**:
```cpp
// Delete all objects from chart
ObjectsDeleteAll(0, -1, -1);

// Delete only vertical lines
ObjectsDeleteAll(0, -1, OBJ_VLINE);

// Delete all objects from main window
ObjectsDeleteAll(0, 0);

// Delete all objects from subwindow 1
ObjectsDeleteAll(0, 1);
```

---

## Moving Objects

### `ObjectMove()`

Changes the coordinates of an object's anchor point.

```cpp
bool ObjectMove(
    long chart_id,
    string object_name,
    int point_index,
    datetime time,
    double price
);
```

**Parameters**:
- `chart_id`: Chart identifier
- `object_name`: Object name
- `point_index`: Anchor point index (0, 1, 2, ...)
- `time`: New time coordinate
- `price`: New price coordinate

**Returns**: true if successful

**Example**:
```cpp
// Move first anchor point of trend line
ObjectMove(0, "MyTrend", 0, newTime, newPrice);

// Move second anchor point
ObjectMove(0, "MyTrend", 1, newTime2, newPrice2);

// Move horizontal line (price only)
ObjectMove(0, "MyHLine", 0, 0, newPrice);

ChartRedraw();
```

---

## Coordinate Conversion

### `ObjectGetTimeByValue()`

Returns the time coordinate for a given price value (for horizontal lines and similar objects).

```cpp
datetime ObjectGetTimeByValue(long chart_id, string object_name, double value);
```

### `ObjectGetValueByTime()`

Returns the price value for a given time coordinate.

```cpp
double ObjectGetValueByTime(long chart_id, string object_name, datetime time, int line_id=0);
```

**Parameters**:
- `line_id`: Line number for objects with multiple lines

**Example**:
```cpp
// Get price at current time on trend line
double price = ObjectGetValueByTime(0, "MyTrend", TimeCurrent());
Print("Trend line price at current time: ", price);
```

---

## Event Handling for Objects

Object events are handled via `OnChartEvent()`.

### Event Types

```cpp
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
    // Object click event
    if(id == CHARTEVENT_OBJECT_CLICK) {
        string clickedObject = sparam;
        Print("Clicked object: ", clickedObject);

        // Handle button click
        if(clickedObject == "MyButton") {
            OnButtonClick();
        }
    }

    // Object drag event
    if(id == CHARTEVENT_OBJECT_DRAG) {
        Print("Object dragged: ", sparam);
    }

    // Object delete event
    if(id == CHARTEVENT_OBJECT_DELETE) {
        Print("Object deleted: ", sparam);
    }

    // Object create event
    if(id == CHARTEVENT_OBJECT_CREATE) {
        Print("Object created: ", sparam);
    }

    // Object end edit (for edit objects)
    if(id == CHARTEVENT_OBJECT_ENDEDIT) {
        Print("Edit completed: ", sparam);
        string newText = ObjectGetString(0, sparam, OBJPROP_TEXT);
        OnTextEdit(sparam, newText);
    }
}
```

---

## Complete Examples

### Example 1: Price Alert Line

```cpp
//+------------------------------------------------------------------+
//| Create horizontal price alert line                                |
//+------------------------------------------------------------------+
void CreateAlertLine(double price, color clr=clrRed) {
    string name = "AlertLine_" + IntegerToString(price);

    // Delete existing if any
    ObjectDelete(0, name);

    // Create horizontal line
    if(ObjectCreate(0, name, OBJ_HLINE, 0, 0, price)) {
        ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
        ObjectSetInteger(0, name, OBJPROP_WIDTH, 2);
        ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DASH);
        ObjectSetString(0, name, OBJPROP_TOOLTIP, "Alert at " + DoubleToString(price, 5));
        ChartRedraw();
    }
}
```

### Example 2: Interactive Button

```cpp
//+------------------------------------------------------------------+
//| Create interactive button                                         |
//+------------------------------------------------------------------+
void CreateButton(string name, int x, int y, int width, int height, string text) {
    // Delete existing
    ObjectDelete(0, name);

    // Create button
    if(ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0)) {
        ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
        ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
        ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
        ObjectSetInteger(0, name, OBJPROP_XSIZE, width);
        ObjectSetInteger(0, name, OBJPROP_YSIZE, height);
        ObjectSetString(0, name, OBJPROP_TEXT, text);
        ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 10);
        ObjectSetInteger(0, name, OBJPROP_BGCOLOR, clrSilver);
        ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, clrBlack);
        ChartRedraw();
    }
}

// Handle button click in OnChartEvent
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam) {
    if(id == CHARTEVENT_OBJECT_CLICK && sparam == "MyButton") {
        Print("Button clicked!");
        // Your action here

        // Reset button state
        ObjectSetInteger(0, "MyButton", OBJPROP_STATE, false);
    }
}
```

### Example 3: Fibonacci Retracement

```cpp
//+------------------------------------------------------------------+
//| Create Fibonacci retracement tool                                 |
//+------------------------------------------------------------------+
void CreateFibo(string name, datetime t1, double p1, datetime t2, double p2) {
    ObjectDelete(0, name);

    if(ObjectCreate(0, name, OBJ_FIBO, 0, t1, p1, t2, p2)) {
        // Set appearance
        ObjectSetInteger(0, name, OBJPROP_COLOR, clrBlue);
        ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, clrRed);
        ObjectSetInteger(0, name, OBJPROP_LEVELSTYLE, STYLE_DASH);

        // Set common Fibonacci levels
        double levels[] = {0.0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0};
        string labels[] = {"0%", "23.6%", "38.2%", "50%", "61.8%", "78.6%", "100%"};

        ObjectSetInteger(0, name, OBJPROP_LEVELS, 7);

        for(int i = 0; i < 7; i++) {
            ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, i, levels[i]);
            ObjectSetString(0, name, OBJPROP_LEVELTEXT, i, labels[i]);
        }

        ChartRedraw();
    }
}
```

### Example 4: Text Label with Current Price

```cpp
//+------------------------------------------------------------------+
//| Create price label that updates with current price                 |
//+------------------------------------------------------------------+
void UpdatePriceLabel() {
    string name = "CurrentPriceLabel";

    // Create label if doesn't exist
    if(ObjectFind(0, name) < 0) {
        if(ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0)) {
            ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
            ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 5);
            ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 20);
            ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 12);
            ObjectSetString(0, name, OBJPROP_FONT, "Arial");
            ObjectSetInteger(0, name, OBJPROP_COLOR, clrLime);
        }
    }

    // Update text
    double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    ObjectSetString(0, name, OBJPROP_TEXT, DoubleToString(bid, _Digits));

    ChartRedraw();
}
```

### Example 5: Clean Up All Objects on Deinit

```cpp
//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
    // Remove all objects created by this EA
    // (Assuming objects start with EA name prefix)
    string prefix = MQL5InfoString(MQL5_PROGRAM_NAME) + "_";

    int total = ObjectsTotal();
    for(int i = total - 1; i >= 0; i--) {
        string name = ObjectName(0, i);
        if(StringFind(name, prefix) == 0) {
            ObjectDelete(0, name);
        }
    }

    ChartRedraw();
}
```

---

## Performance Best Practices

1. **Minimize Object Count**: Too many objects slow down chart performance
2. **Use Redraw Sparingly**: Call `ChartRedraw()` only after batch updates
3. **Delete Unused Objects**: Clean up temporary objects
4. **Unique Naming**: Use consistent naming conventions (prefixes)
5. **Check Object Existence**: Use `ObjectFind()` before accessing properties
6. **Avoid Frequent Property Changes**: Update properties only when needed
7. **Use Prefixes**: Name objects with EA/indicator prefix for easy cleanup

---

## Common Patterns

### Object Prefix Pattern

```cpp
#define OBJ_PREFIX "MyEA_"

string CreateObjectName(string suffix) {
    return OBJ_PREFIX + suffix;
}

void CleanupMyObjects() {
    int total = ObjectsTotal();
    for(int i = total - 1; i >= 0; i--) {
        string name = ObjectName(0, i);
        if(StringFind(name, OBJ_PREFIX) == 0) {
            ObjectDelete(0, name);
        }
    }
}
```

### Object State Management

```cpp
// Check if object exists
bool ObjectExists(string name) {
    return (ObjectFind(0, name) >= 0);
}

// Toggle object visibility
void ToggleObjectVisibility(string name) {
    bool visible = ObjectGetInteger(0, name, OBJPROP_TIME) != 0;
    ObjectSetInteger(0, name, OBJPROP_TIME, visible ? 0 : TimeCurrent());
}
```

---

## See Also

- [Charts](./charts.md) - Chart operations
- [Constants](./constants.md) - Object property enumerations
- [Object Functions Official Docs](https://www.mql5.com/en/docs/objects)
- [Object Types Enumeration](https://www.mql5.com/en/docs/constants/objectconstants/enum_object)
