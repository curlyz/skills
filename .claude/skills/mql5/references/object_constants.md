# Object Constants

**Source:** https://www.mql5.com/en/docs/constants/objectconstants
**Last Updated:** 2025-02-01
**Priority:** P3 (Enhancement)
**Category:** Constants

---

## Table of Contents

1. [Overview](#overview)
2. [Object Types](#object-types)
3. [Object Properties](#object-properties)
4. [Object Positioning](#object-positioning)
5. [Object Binding Methods](#object-binding-methods)
6. [Chart Corners](#chart-corners)
7. [Visibility Options](#visibility-options)
8. [Elliott Wave Levels](#elliott-wave-levels)
9. [Gann Objects](#gann-objects)
10. [Web Colors](#web-colors)
11. [Wingdings](#wingdings)
12. [Usage Examples](#usage-examples)
13. [See Also](#see-also)

---

## Overview

MQL5 supports 44 graphical objects that can be created and displayed in price charts. These constants are organized into 9 main groups:

- **Object Types** - 44 different graphical object types
- **Object Properties** - Properties for configuring object appearance and behavior
- **Object Positioning** - Methods for binding objects to charts
- **Chart Corners** - Corners where objects can be positioned
- **Visibility Options** - Timeframe visibility settings
- **Elliott Wave Levels** - Gradation of waves for technical analysis
- **Gann Objects** - Trend constants for Gann fan and grid
- **Web Colors** - Predefined web color constants
- **Wingdings** - Character codes for Wingdings font

These constants are used with functions like `ObjectCreate()`, `ObjectSetInteger()`, `ObjectGetInteger()`, etc.

---

## Object Types

### ENUM_OBJECT

The ENUM_OBJECT enumeration defines the types of graphical objects available in MQL5:

#### Trend and Line Objects
| Constant | Description |
|----------|-------------|
| OBJ_TREND | Trend line |
| OBJ_CHANNEL | Trend channel |
| OBJ_GANN_CHANNEL | Gann channel |
| OBJ_STDDEVCHANNEL | Standard deviation channel |
| OBJ_REGRESSION | Linear regression channel |
| OBJ_TREND_BY_ANGLE | Trend line by angle |
| OBJ_EXTENDED | Extended line (parallel to trend) |

#### Horizontal and Vertical Lines
| Constant | Description |
|----------|-------------|
| OBJ_HLINE | Horizontal line |
| OBJ_VLINE | Vertical line |
| OBJ_ARROW | Arrow |
| OBJ_TEXT | Text label |
| OBJ_LABEL | Label |

#### Geometric Shapes
| Constant | Description |
|----------|-------------|
| OBJ_RECTANGLE | Rectangle |
| OBJ_TRIANGLE | Triangle |
| OBJ_ELLIPSE | Ellipse |
| OBJ_CYCLES | Cycles |
| OBJ_FIBO_CHANNEL | Fibonacci channel |
| OBJ_FIBO_EXPANSION | Fibonacci expansion |
| OBJ_FIBO_FAN | Fibonacci fan |
| OBJ_FIBO_ARC | Fibonacci arc |
| OBJ_FIBO_RETRACEMENT | Fibonacci retracement |

#### Chart Objects
| Constant | Description |
|----------|-------------|
| OBJ_CHART | Chart (embedded chart in another chart) |
| OBJ_BITMAP | Bitmap image |
| OBJ_BUTTON | Button (graphical button) |
| OBJ_EDIT | Edit field (input field) |

#### Price and Time Objects
| Constant | Description |
|----------|-------------|
| OBJ_VERTICAL_LINE | Vertical line |
| OBJ_HISTOGRAM | Histogram |
| OBJ_PITCHFORK | Pitchfork |
| OBJ_RECTANGLE_LABEL | Rectangle with text label |
| OBJ_IMAGE | Image |

#### Special Objects
| Constant | Description |
|----------|-------------|
| OBJ_EVENT | Event marker |
| OBJ_NONE | No object (used for clearing) |

### Object Type Examples

```mql5
// Create different types of objects
void CreateVariousObjects()
{
   // Create trend line
   ObjectCreate(0, "TrendLine", OBJ_TREND, 0,
                 D'2024.01.01 00:00', 1.1000,
                 D'2024.01.15 00:00', 1.0500);

   // Create horizontal line
   ObjectCreate(0, "SupportLine", OBJ_HLINE, 0, 0, 1.0800);

   // Create rectangle
   ObjectCreate(0, "PriceRange", OBJ_RECTANGLE, 0,
                 D'2024.01.10 00:00', 1.0900,
                 D'2024.01.20 00:00', 1.0700);

   // Create text label
   ObjectCreate(0, "LabelText", OBJ_TEXT, 0,
                 D'2024.01.01 00:00', 1.1000);
   ObjectSetString(0, "LabelText", OBJPROP_TEXT, "Buy Signal");
}
```

### Object Type Selection Function

```mql5
// Get object type description
string GetObjectTypeDescription(ENUM_OBJECT objectType)
{
   switch(objectType)
   {
      case OBJ_TREND:        return "Trend Line";
      case OBJ_CHANNEL:      return "Channel";
      case OBJ_GANN_CHANNEL: return "Gann Channel";
      case OBJ_STDDEVCHANNEL: return "Standard Deviation Channel";
      case OBJ_REGRESSION:   return "Regression Channel";
      case OBJ_HLINE:        return "Horizontal Line";
      case OBJ_VLINE:        return "Vertical Line";
      case OBJ_TEXT:         return "Text Label";
      case OBJ_RECTANGLE:    return "Rectangle";
      case OBJ_TRIANGLE:     return "Triangle";
      case OBJ_ELLIPSE:      return "Ellipse";
      case OBJ_ARROW:        return "Arrow";
      case OBJ_LABEL:        return "Label";
      case OBJ_BUTTON:       return "Button";
      case OBJ_EDIT:         return "Edit Field";
      case OBJ_BITMAP:       return "Bitmap Image";
      case OBJ_CHART:        return "Embedded Chart";
      default:              return "Unknown Object Type";
   }
}
```

---

## Object Properties

### Object Property Constants

Object properties are used to configure the appearance and behavior of graphical objects.

#### Color and Appearance Properties
| Property | Type | Description |
|----------|------|-------------|
| OBJPROP_COLOR | color | Object color |
| OBJPROP_BGCOLOR | color | Background color |
| OBJPROP_BORDER_COLOR | color | Border color |
| OBJPROP_BACK | bool | Display background |
| OBJPROP_BOLD | bool | Bold text |
| OBJPROP_SELECTABLE | bool | Object can be selected |
| OBJPROP_SELECTED | bool | Object is selected |
| OBJPROP_READONLY | bool | Text is read-only |

#### Position and Size Properties
| Property | Type | Description |
|----------|------|-------------|
| OBJPROP_XDISTANCE | int | X coordinate from chart edge |
| OBJPROP_YDISTANCE | int | Y coordinate from chart edge |
| OBJPROP_XSIZE | int | Object width |
| OBJPROP_YSIZE | int | Object height |
| OBJPROP_ANGLE | double | Object angle (for text/labels) |
| OBJPROP_STATE | int | Button state (pressed/unpressed) |

#### Content Properties
| Property | Type | Description |
|----------|------|-------------|
| OBJPROP_TEXT | string | Object text content |
| OBJPROP_FONT | string | Font name |
| OBJPROP_FONTSIZE | int | Font size |
| OBJPROP_TIME | datetime | Time coordinate |
| OBJPROP_PRICE | double | Price coordinate |

#### Chart-Specific Properties
| Property | Type | Description |
|----------|------|-------------|
| OBJPROP_CHART_ID | long | Chart ID |
| OBJPROP_PERIOD | int | Chart timeframe |
| OBJPROP_SYMBOL | string | Chart symbol |
| OBJPROP_SCALE | double | Chart scale |
| OBJPROP_CORNER | int | Chart corner |
| OBJPROP_DEVIATION | double | Deviation (for standard deviation) |

#### Level Properties
| Property | Type | Description |
|----------|------|-------------|
| OBJPROP_LEVELS | int | Number of levels |
| OBJPROP_LEVELCOLOR | color | Level line color |
| OBJPROP_LEVELSTYLE | int | Level line style |
| OBJPROP_LEVELVALUE | double | Level value |
| OBJPROP_LEVELTEXT | string | Level description |
| OBJPROP_LEVELWIDTH | int | Level line width |

### Property Setting Examples

```mql5
// Configure object appearance
void ConfigureObject(string name, ENUM_OBJECT type)
{
   // Set colors
   ObjectSetInteger(0, name, OBJPROP_COLOR, clrBlue);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, C'240,240,240');
   ObjectSetInteger(0, name, OBJPROP_BACK, true);

   // Set text properties
   ObjectSetString(0, name, OBJPROP_TEXT, "Signal");
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 12);
   ObjectSetInteger(0, name, OBJPROP_BOLD, true);

   // Set position
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 50);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 100);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, 200);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, 30);
}

// Get object property
long GetObjectProperty(string name, ENUM_OBJECT_PROPERTY prop)
{
   return ObjectGetInteger(0, name, prop);
}
```

### Object Property Enumeration

```mql5
// Get all object properties
void DisplayObjectProperties(string objectName)
{
   Print("Object: ", objectName);
   Print("Type: ", ObjectGetInteger(0, objectName, OBJPROP_TYPE));
   Print("Color: ", ObjectGetInteger(0, objectName, OBJPROP_COLOR));
   Print("Text: ", ObjectGetString(0, objectName, OBJPROP_TEXT));
   Print("X Distance: ", ObjectGetInteger(0, objectName, OBJPROP_XDISTANCE));
   Print("Y Distance: ", ObjectGetInteger(0, objectName, OBJPROP_YDISTANCE));
   Print("Width: ", ObjectGetInteger(0, objectName, OBJPROP_XSIZE));
   Print("Height: ", ObjectGetInteger(0, objectName, OBJPROP_YSIZE));
   Print("Selectable: ", ObjectGetInteger(0, objectName, OBJPROP_SELECTABLE));
   Print("Selected: ", ObjectGetInteger(0, objectName, OBJPROP_SELECTED));
}
```

---

## Object Positioning

### Object Binding Methods

Objects can be bound to charts using different methods:

| Method | Description |
|--------|-------------|
| Binding to chart corners | Objects positioned relative to chart corners |
| Binding to time and price | Objects positioned at specific time/price coordinates |
| Binding to time only | Objects positioned at specific times |
| Binding to price only | Objects positioned at specific price levels |

### Positioning Constants

| Constant | Description |
|----------|-------------|
| OBJPROP_CORNER | Chart corner for positioning |
| OBJPROP_XDISTANCE | Horizontal distance from corner |
| OBJPROP_YDISTANCE | Vertical distance from corner |
| OBJPROP_TIME | Time coordinate for binding |
| OBJPROP_PRICE | Price coordinate for binding |

### Positioning Examples

```mql5
// Position object by corner
void PositionByCorner(string name, ENUM_CORNER corner, int x, int y)
{
   ObjectSetInteger(0, name, OBJPROP_CORNER, corner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
}

// Position object by time and price
void PositionByTimePrice(string name, datetime time, double price)
{
   ObjectSetInteger(0, name, OBJPROP_TIME, time);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
}

// Position object relative to another object
void PositionRelative(string name, string refName, int xOffset, int yOffset)
{
   long refX = ObjectGetInteger(0, refName, OBJPROP_XDISTANCE);
   long refY = ObjectGetInteger(0, refName, OBJPROP_YDISTANCE);

   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, refX + xOffset);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, refY + yOffset);
}
```

---

## Chart Corners

### ENUM_CORNER

Constants defining chart corners for object positioning:

| Constant | Value | Description |
|----------|-------|-------------|
| CORNER_LEFT_UPPER | 0 | Upper left corner |
| CORNER_LEFT_LOWER | 1 | Lower left corner |
| CORNER_RIGHT_UPPER | 2 | Upper right corner |
| CORNER_RIGHT_LOWER | 3 | Lower right corner |

### Corner Positioning Examples

```mql5
// Position object in different corners
void PositionInCorner(string name, ENUM_CORNER corner)
{
   ObjectSetInteger(0, name, OBJPROP_CORNER, corner);

   switch(corner)
   {
      case CORNER_LEFT_UPPER:
         ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 10);
         break;

      case CORNER_RIGHT_UPPER:
         ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 10);
         break;

      case CORNER_LEFT_LOWER:
         ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 10);
         break;

      case CORNER_RIGHT_LOWER:
         ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 10);
         break;
   }
}
```

---

## Visibility Options

### Visibility Constants

Constants for controlling object visibility across timeframes:

| Constant | Description |
|----------|-------------|
| OBJPROP_PERIOD | Timeframe visibility |
| OBJPROP_DEVIATION | Deviation settings |
| OBJPROP_STATE | Object state |

### Visibility Examples

```mql5
// Set object visibility across timeframes
void SetObjectVisibility(string name, ENUM_TIMEFRAMES period)
{
   ObjectSetInteger(0, name, OBJPROP_PERIOD, period);
}

// Toggle object visibility
void ToggleObjectVisibility(string name)
{
   long currentPeriod = ObjectGetInteger(0, name, OBJPROP_PERIOD);
   long newPeriod = (currentPeriod == PERIOD_CURRENT) ? PERIOD_D1 : PERIOD_CURRENT;
   ObjectSetInteger(0, name, OBJPROP_PERIOD, newPeriod);
}
```

---

## Elliott Wave Levels

### Elliott Wave Constants

Constants for Elliott Wave analysis:

| Constant | Description |
|----------|-------------|
| OBJPROP_DEGREE | Marking level of Elliott Wave |
| OBJPROP_DRAWLINES | Display of lines for marking |

### Elliott Wave Examples

```mql5
// Create Elliott Wave object
void CreateElliottWave(string name, int degree)
{
   ObjectCreate(0, name, OBJ_TRIANGLE, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_DEGREE, degree);
   ObjectSetInteger(0, name, OBJPROP_DRAWLINES, true);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clrGreen);
}
```

---

## Gann Objects

### Gann Constants

Constants for Gann fan and grid objects:

| Constant | Description |
|----------|-------------|
| OBJPROP_DIRECTION | Object trend (Gann) |
| OBJPROP_SCALE | Scale (properties of Gann) |

### Gann Examples

```mql5
// Create Gann fan
void CreateGannFan(string name)
{
   ObjectCreate(0, name, OBJ_GANN_CHANNEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_DIRECTION, 1);
   ObjectSetDouble(0, name, OBJPROP_SCALE, 1.0);
}
```

---

## Web Colors

### Web Color Constants

Predefined web color constants:

| Constant | RGB Value | Description |
|----------|-----------|-------------|
| clrAliceBlue | C'240,248,255' | Alice Blue |
| clrAntiqueWhite | C'250,235,215' | Antique White |
| clrAqua | C'0,255,255' | Aqua |
| clrAquamarine | C'127,255,212' | Aquamarine |
| clrAzure | C'240,255,255' | Azure |
| clrBeige | C'245,245,220' | Beige |
| clrBisque | C'255,228,196' | Bisque |
| clrBlack | C'0,0,0' | Black |
| BlanchedAlmond | C'255,235,205' | Blanched Almond |
| clrBlue | C'0,0,255' | Blue |
| clrBlueViolet | C'138,43,226' | Blue Violet |
| clrBrown | C'165,42,42' | Brown |
| clrBurlywood | C'222,184,135' | Burlywood |
| clrCadetBlue | C'95,158,160' | Cadet Blue |
| clrChartreuse | C'127,255,0' | Chartreuse |
| clrChocolate | C'210,105,30' | Chocolate |
| clrCoral | C'255,127,80' | Coral |
| clrCornflowerBlue | C'100,149,237' | Cornflower Blue |
| clrCornsilk | C'255,248,220' | Cornsilk |
| clrCrimson | C'220,20,60' | Crimson |
| clrCyan | C'0,255,255' | Cyan |
| clrDarkBlue | C'0,0,139' | Dark Blue |
| clrDarkCyan | C'0,139,139' | Dark Cyan |
| clrDarkGoldenrod | C'184,134,11' | Dark Goldenrod |
| clrDarkGray | C'169,169,169' | Dark Gray |
| clrDarkGreen | C'0,100,0' | Dark Green |
| clrDarkKhaki | C'189,183,107' | Dark Khaki |
| clrDarkMagenta | C'139,0,139' | Dark Magenta |
| clrDarkOliveGreen | C'85,107,47' | Dark Olive Green |
| clrDarkOrange | C'255,140,0' | Dark Orange |
| clrDarkOrchid | C'153,50,204' | Dark Orchid |
| clrDarkRed | C'139,0,0' | Dark Red |
| clrDarkSalmon | C'233,150,122' | Dark Salmon |
| clrDarkSeaGreen | C'143,188,143' | Dark Sea Green |
| clrDarkSlateBlue | C'72,61,139' | Dark Slate Blue |
| clrDarkSlateGray | C'47,79,79' | Dark Slate Gray |
| clrDarkTurquoise | C'0,206,209' | Dark Turquoise |
| clrDarkViolet | C'148,0,211' | Dark Violet |
| clrDeepPink | C'255,20,147' | Deep Pink |
| clrDeepSkyBlue | C'0,191,255' | Deep Sky Blue |
| clrDimGray | C'105,105,105' | Dim Gray |
| clrDodgerBlue | C'30,144,255' | Dodger Blue |
| clrFireBrick | C'178,34,34' | Fire Brick |
| clrFloralWhite | C'255,250,240' | Floral White |
| clrForestGreen | C'34,139,34' | Forest Green |
| clrFuchsia | C'255,0,255' | Fuchsia |
| clrGainsboro | C'220,220,220' | Gainsboro |
| clrGhostWhite | C'248,248,255' | Ghost White |
| clrGold | C'255,215,0' | Gold |
| clrGoldenrod | C'218,165,32' | Goldenrod |
| clrGray | C'128,128,128' | Gray |
| clrGreen | C'0,128,0' | Green |
| clrGreenYellow | C'173,255,47' | Green Yellow |
| clrHoneydew | C'240,255,240' | Honeydew |
| clrHotPink | C'255,105,180' | Hot Pink |
| clrIndianRed | C'205,92,92' | Indian Red |
| clrIndigo | C'75,0,130' | Indigo |
| clrIvory | C'255,255,240' | Ivory |
| clrKhaki | C'240,230,140' | Khaki |
| clrLavender | C'230,230,250' | Lavender |
| clrLavenderBlush | C'255,240,245' | Lavender Blush |
| clrLawnGreen | C'124,252,0' | Lawn Green |
| clrLemonChiffon | C'255,250,205' | Lemon Chiffon |
| clrLightBlue | C'173,216,230' | Light Blue |
| clrLightCoral | C'240,128,128' | Light Coral |
| clrLightCyan | C'224,255,255' | Light Cyan |
| clrLightGoldenrod | C'238,221,130' | Light Goldenrod |
| clrLightGray | C'211,211,211' | Light Gray |
| clrLightGreen | C'144,238,144' | Light Green |
| clrLightPink | C'255,182,193' | Light Pink |
| clrLightSalmon | C'255,160,122' | Light Salmon |
| clrLightSeaGreen | C'32,178,170' | Light Sea Green |
| clrLightSkyBlue | C'135,206,250' | Light Sky Blue |
| clrLightSlateGray | C'119,136,153' | Light Slate Gray |
| clrLightSteelBlue | C'176,196,222' | Light Steel Blue |
| clrLightYellow | C'255,255,224' | Light Yellow |
| clrLime | C'0,255,0' | Lime |
| clrLimeGreen | C'0,255,127' | Lime Green |
| clrLinen | C'250,240,230' | Linen |
| clrMagenta | C'255,0,255' | Magenta |
| clrMaroon | C'128,0,0' | Maroon |
| clrMediumAquamarine | C'102,205,170' | Medium Aquamarine |
| clrMediumBlue | C'0,0,205' | Medium Blue |
| clrMediumOrchid | C'186,85,211' | Medium Orchid |
| clrMediumPurple | C'147,112,219' | Medium Purple |
| clrMediumSeaGreen | C'60,179,113' | Medium Sea Green |
| clrMediumSlateBlue | C'123,104,238' | Medium Slate Blue |
| clrMediumSpringGreen | C'0,250,154' | Medium Spring Green |
| clrMediumTurquoise | C'72,209,204' | Medium Turquoise |
| clrMediumVioletRed | C'199,21,133' | Medium Violet Red |
| clrMidnightBlue | C'25,25,112' | Midnight Blue |
| clrMintCream | C'245,255,250' | Mint Cream |
| clrMistyRose | C'255,228,225' | Misty Rose |
| clrMoccasin | C'255,228,181' | Moccasin |
| clrNavajoWhite | C'255,222,173' | Navajo White |
| clrNavy | C'0,0,128' | Navy |
| clrOldLace | C'253,245,230' | Old Lace |
| clrOlive | C'128,128,0' | Olive |
| clrOliveDrab | C'107,142,35' | Olive Drab |
| clrOrange | C'255,165,0' | Orange |
| clrOrangeRed | C'255,69,0' | Orange Red |
| clrOrchid | C'218,112,214' | Orchid |
| clrPaleGoldenrod | C'238,232,170' | Pale Goldenrod |
| clrPaleGreen | C'152,251,152' | Pale Green |
| clrPaleTurquoise | C'175,238,238' | Pale Turquoise |
| clrPaleVioletRed | C'219,112,147' | Pale Violet Red |
| clrPapayaWhip | C'255,239,213' | Papaya Whip |
| clrPeachPuff | C'255,218,185' | Peach Puff |
| clrPeru | C'205,133,63' | Peru |
| clrPink | C'255,192,203' | Pink |
| clrPlum | C'221,160,221' | Plum |
| clrPowderBlue | C'176,224,230' | Powder Blue |
| clrPurple | C'128,0,128' | Purple |
| clrRed | C'255,0,0' | Red |
| clrRosyBrown | C'188,143,143' | Rosy Brown |
| clrRoyalBlue | C'65,105,225' | Royal Blue |
| clrSaddleBrown | C'139,69,19' | Saddle Brown |
| clrSalmon | C'250,128,114' | Salmon |
| clrSandyBrown | C'244,164,96' | Sandy Brown |
| clrSeaGreen | C'46,139,87' | Sea Green |
| clrSeashell | C'255,245,238' | Seashell |
| clrSienna | C'160,82,45' | Sienna |
| clrSilver | C'192,192,192' | Silver |
| clrSkyBlue | C'135,206,235' | Sky Blue |
| clrSlateBlue | C'106,90,205' | Slate Blue |
| clrSlateGray | C'112,128,144' | Slate Gray |
| clrSnow | C'255,250,250' | Snow |
| clrSpringGreen | C'0,255,127' | Spring Green |
| clrSteelBlue | C'70,130,180' | Steel Blue |
| clrTan | C'210,180,140' | Tan |
| clrTeal | C'0,128,128' | Teal |
| clrThistle | C'216,191,216' | Thistle |
| clrTomato | C'255,99,71' | Tomato |
| clrTurquoise | C'64,224,208' | Turquoise |
| clrViolet | C'238,130,238' | Violet |
| clrWheat | C'245,222,179' | Wheat |
| clrWhite | C'255,255,255' | White |
| clrWhiteSmoke | C'245,245,245' | White Smoke |
| clrYellow | C'255,255,0' | Yellow |
| clrYellowGreen | C'154,205,50' | Yellow Green |

### Color Usage Examples

```mql5
// Use web colors for objects
void ColorObjectsWithWebColors()
{
   // Create objects with different web colors
   ObjectCreate(0, "RedLine", OBJ_HLINE, 0, 0, 1.0000);
   ObjectSetInteger(0, "RedLine", OBJPROP_COLOR, clrRed);

   ObjectCreate(0, "BlueBox", OBJ_RECTANGLE, 0,
                 D'2024.01.01 00:00', 1.0100,
                 D'2024.01.02 00:00', 1.0050);
   ObjectSetInteger(0, "BlueBox", OBJPROP_COLOR, clrBlue);
   ObjectSetInteger(0, "BlueBox", OBJPROP_BGCOLOR, C'0,0,255,50'); // Semi-transparent
}

// Custom color function
color GetPriceColor(double price, double previousPrice)
{
   if(price > previousPrice) return clrGreen;
   if(price < previousPrice) return clrRed;
   return clrBlue;
}
```

---

## Wingdings

### Wingdings Character Codes

Character codes for Wingdings font objects:

| Code | Character | Description |
|------|-----------|-------------|
| 33 | ✓ | Check mark |
| 34 | ✗ | Cross mark |
| 35 | ▲ | Up arrow |
| 36 | ▼ | Down arrow |
| 37 | ◼ | Black square |
| 38 | ◻ | White square |
| 39 | ● | Black circle |
| 40 | ○ | White circle |
| 41 | ► | Right triangle |
| 42 | ◄ | Left triangle |
| 43 | ▶ | Play button |
| 44 | ◀ | Previous button |
| 45 | ▷ | Next button |
| 46 | ↗ | Up-right arrow |
| 47 | ↘ | Down-right arrow |
| 48 | ↖ | Up-left arrow |
| 49 | ↙ | Down-left arrow |

### Wingdings Usage Examples

```mql5
// Use Wingdings in text objects
void CreateWingdingsObjects()
{
   // Create check mark object
   ObjectCreate(0, "CheckMark", OBJ_TEXT, 0,
                 D'2024.01.01 00:00', 1.0000);
   ObjectSetString(0, "CheckMark", OBJPROP_TEXT, CharToString(33));
   ObjectSetString(0, "CheckMark", OBJPROP_FONT, "Wingdings");
   ObjectSetInteger(0, "CheckMark", OBJPROP_FONTSIZE, 16);
   ObjectSetInteger(0, "CheckMark", OBJPROP_COLOR, clrGreen);

   // Create directional arrow objects
   ObjectCreate(0, "UpArrow", OBJ_TEXT, 0,
                 D'2024.01.02 00:00', 1.0050);
   ObjectSetString(0, "UpArrow", OBJPROP_TEXT, CharToString(35));
   ObjectSetString(0, "UpArrow", OBJPROP_FONT, "Wingdings");
   ObjectSetInteger(0, "UpArrow", OBJPROP_FONTSIZE, 20);
   ObjectSetInteger(0, "UpArrow", OBJPROP_COLOR, clrBlue);
}
```

---

## Usage Examples

### Example 1: Create Trend Line with Custom Properties

```mql5
// Create trend line with all properties
void CreateTrendLine()
{
   // Create trend line object
   ObjectCreate(0, "MyTrendLine", OBJ_TREND, 0,
                 D'2024.01.01 00:00', 1.1000,
                 D'2024.01.15 00:00', 1.0500);

   // Set appearance properties
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_COLOR, clrRed);
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_BACK, false);
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_RAY_RIGHT, true);

   // Set text properties
   ObjectSetString(0, "MyTrendLine", OBJPROP_TEXT, "Resistance Level");
   ObjectSetString(0, "MyTrendLine", OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_FONTSIZE, 10);

   // Set position
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_CORNER, CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_XDISTANCE, 10);
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_YDISTANCE, 10);

   // Make it selectable
   ObjectSetInteger(0, "MyTrendLine", OBJPROP_SELECTABLE, true);
}
```

### Example 2: Create Rectangle with Fill

```mql5
// Create filled rectangle
void CreateFilledRectangle(string name, datetime start, double top,
                           datetime end, double bottom)
{
   // Create rectangle
   ObjectCreate(0, name, OBJ_RECTANGLE, 0, start, top, end, bottom);

   // Set appearance
   ObjectSetInteger(0, name, OBJPROP_COLOR, clrBlue);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, C'0,0,255,100'); // Semi-transparent blue
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);

   // Set text
   ObjectSetString(0, name, OBJPROP_TEXT, "Trade Zone");
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 12);
   ObjectSetInteger(0, name, OBJPROP_BOLD, true);

   // Position
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 50);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 50);
}
```

### Example 3: Create Interactive Button

```mql5
// Create interactive button
void CreateInteractiveButton()
{
   // Create button
   ObjectCreate(0, "BuyButton", OBJ_BUTTON, 0, 0, 0);

   // Set properties
   ObjectSetInteger(0, "BuyButton", OBJPROP_XDISTANCE, 100);
   ObjectSetInteger(0, "BuyButton", OBJPROP_YDISTANCE, 100);
   ObjectSetInteger(0, "BuyButton", OBJPROP_XSIZE, 100);
   ObjectSetInteger(0, "BuyButton", OBJPROP_YSIZE, 30);

   // Set appearance
   ObjectSetInteger(0, "BuyButton", OBJPROP_COLOR, clrGreen);
   ObjectSetInteger(0, "BuyButton", OBJPROP_BGCOLOR, C'0,255,0,200'); // Semi-transparent
   ObjectSetInteger(0, "BuyButton", OBJPROP_STATE, 0); // Normal state

   // Set text
   ObjectSetString(0, "BuyButton", OBJPROP_TEXT, "BUY");
   ObjectSetString(0, "BuyButton", OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, "BuyButton", OBJPROP_FONTSIZE, 14);
   ObjectSetInteger(0, "BuyButton", OBJPROP_BOLD, true);
}

// Handle button click
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_OBJECT_CLICK)
   {
      if(sparam == "BuyButton")
      {
         // Handle buy button click
         Print("Buy button clicked!");

         // Change button appearance
         ObjectSetInteger(0, "BuyButton", OBJPROP_STATE, 1); // Pressed state
         ObjectSetInteger(0, "BuyButton", OBJPROP_COLOR, clrDarkGreen);
      }
   }
}
```

### Example 4: Create Fibonacci Retracement

```mql5
// Create Fibonacci retracement tool
void CreateFibonacciRetracement(string name, datetime start, double high,
                               datetime end, double low)
{
   // Create Fibonacci object
   ObjectCreate(0, name, OBJ_FIBO_RETRACEMENT, 0,
                 start, high, end, low);

   // Set properties
   ObjectSetInteger(0, name, OBJPROP_COLOR, clrBlue);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, true);

   // Set levels
   ObjectSetInteger(0, name, OBJPROP_LEVELS, 5);

   // Set level values and colors
   ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, 0, 0.0);     // 0%
   ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, 1, 0.236);   // 23.6%
   ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, 2, 0.382);   // 38.2%
   ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, 3, 0.5);     // 50%
   ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, 4, 0.618);   // 61.8%
   ObjectSetDouble(0, name, OBJPROP_LEVELVALUE, 5, 1.0);     // 100%

   // Set level colors
   ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, 0, clrRed);
   ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, 1, clrOrange);
   ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, 2, clrYellow);
   ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, 3, clrGreen);
   ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, 4, clrBlue);
   ObjectSetInteger(0, name, OBJPROP_LEVELCOLOR, 5, clrPurple);

   // Set level texts
   ObjectSetString(0, name, OBJPROP_LEVELTEXT, 0, "0%");
   ObjectSetString(0, name, OBJPROP_LEVELTEXT, 1, "23.6%");
   ObjectSetString(0, name, OBJPROP_LEVELTEXT, 2, "38.2%");
   ObjectSetString(0, name, OBJPROP_LEVELTEXT, 3, "50%");
   ObjectSetString(0, name, OBJPROP_LEVELTEXT, 4, "61.8%");
   ObjectSetString(0, name, OBJPROP_LEVELTEXT, 5, "100%");

   // Make it editable
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTED, true);
}
```

### Example 5: Dynamic Object Creation Based on Strategy

```mql5
// Create objects based on trading signals
void CreateStrategyObjects()
{
   double currentPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ma20 = iMA(_Symbol, PERIOD_H1, 20, 0, MODE_SMA, PRICE_CLOSE, 0);
   double ma50 = iMA(_Symbol, PERIOD_H1, 50, 0, MODE_SMA, PRICE_CLOSE, 0);

   // Create buy signal line (price above MA20)
   if(currentPrice > ma20)
   {
      ObjectCreate(0, "BuySignal", OBJ_HLINE, 0, 0, currentPrice);
      ObjectSetInteger(0, "BuySignal", OBJPROP_COLOR, clrGreen);
      ObjectSetString(0, "BuySignal", OBJPROP_TEXT, "Buy Zone");
   }

   // Create resistance line (price below MA50)
   if(currentPrice < ma50)
   {
      ObjectCreate(0, "SellSignal", OBJ_HLINE, 0, 0, currentPrice);
      ObjectSetInteger(0, "SellSignal", OBJPROP_COLOR, clrRed);
      ObjectSetString(0, "SellSignal", OBJPROP_TEXT, "Sell Zone");
   }

   // Create support line at recent low
   double low = Low[iLowest(_Symbol, PERIOD_H1, MODE_LOW, 50, 0)];
   ObjectCreate(0, "Support", OBJ_HLINE, 0, 0, low);
   ObjectSetInteger(0, "Support", OBJPROP_COLOR, clrBlue);
   ObjectSetString(0, "Support", OBJPROP_TEXT, "Support");

   // Redraw to show objects
   ChartRedraw(0);
}
```

### Example 6: Object Management Utilities

```mql5
// Delete all objects of a specific type
void DeleteObjectsByType(ENUM_OBJECT objectType)
{
   string name;
   for(int i = ObjectsTotal(0) - 1; i >= 0; i--)
   {
      name = ObjectName(0, i);
      if(ObjectGetInteger(0, name, OBJPROP_TYPE) == objectType)
      {
         ObjectDelete(0, name);
      }
   }
}

// Move object to new position
void MoveObject(string name, datetime newTime, double newPrice)
{
   if(ObjectType(0, name) == OBJ_TEXT || ObjectType(0, name) == OBJ_LABEL)
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, newTime);
      ObjectSetDouble(0, name, OBJPROP_PRICE, newPrice);
   }
   else if(ObjectType(0, name) == OBJ_HLINE)
   {
      ObjectSetDouble(0, name, OBJPROP_PRICE, newPrice);
   }
   else if(ObjectType(0, name) == OBJ_TREND || ObjectType(0, name) == OBJ_CHANNEL)
   {
      // For trend lines, need to get existing points and update
      datetime time1 = (datetime)ObjectGetInteger(0, name, OBJPROP_TIME, 0);
      double price1 = ObjectGetDouble(0, name, OBJPROP_PRICE, 0);
      datetime time2 = (datetime)ObjectGetInteger(0, name, OBJPROP_TIME, 1);
      double price2 = ObjectGetDouble(0, name, OBJPROP_PRICE, 1);

      ObjectSetInteger(0, name, OBJPROP_TIME, 0, newTime);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 0, newPrice);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, time2);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 1, price2);
   }
}

// Check if object exists
bool ObjectExists(string name)
{
   for(int i = 0; i < ObjectsTotal(0); i++)
   {
      if(ObjectName(0, i) == name)
         return true;
   }
   return false;
}
```

---

## See Also

- [Chart Operations](chart_operations.md) - Chart manipulation functions
- [Event Handling](event_handling.md) - Chart event handling
- [Timeseries Functions](timeseries_functions.md) - Price data access
- [Common Functions](common_functions.md) - Object management functions

---

## External Resources

### Official Documentation

- [Objects Constants - Overview](https://www.mql5.com/en/docs/constants/objectconstants) - Main object constants page
- [Object Types](https://www.mql5.com/en/docs/constants/objectconstants/object_types) - All 44 object types
- [Object Properties](https://www.mql5.com/en/docs/constants/objectconstants/object_properties) - Object property enumerations
- [Object Functions](https://www.mql5.com/en/docs/constants/objectconstants/object_functions) - Working with objects

### Related Documentation

- [Chart Events](https://www.mql5.com/en/docs/constants/chartconstants/enums_chart_event) - Chart event handling
- [Web Colors Reference](https://www.mql5.com/en/docs/constants/objectconstants/web_colors) - Complete color list

---

**Last Updated:** 2025-02-01
**Total Object Types:** 44
**Total Constants:** 200+
**Total Sections:** 12

---

## Notes

- Objects can be created programmatically using ObjectCreate()
- Object properties can be modified using ObjectSetInteger(), ObjectSetDouble(), ObjectSetString()
- Objects can be deleted using ObjectDelete()
- Objects respond to chart events like clicks and drags
- Objects persist across chart sessions unless explicitly deleted
- Use ChartRedraw() to immediately display object changes