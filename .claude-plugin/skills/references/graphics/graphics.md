# Graphics and Canvas in MQL5

MQL5 provides powerful graphics capabilities through the Canvas class, allowing you to create custom visualizations, indicators, and interactive elements directly on charts.

## Overview

Graphics capabilities include:
- **CCanvas class**: 2D drawing on chart or off-screen
- **Custom indicators**: Visual buffers for plotting
- **Chart objects**: Lines, shapes, labels, buttons
- **Graphical panels**: Custom UI panels
- **Price visualization**: Custom chart types

## CCanvas Class

### Basic Canvas Setup

```mql5
#include <Graphics/Graphic.mqh>

// Canvas object
CCanvas canvas;

int OnInit() {
    // Create canvas on chart
    if(!canvas.CreateBitmapLabel(0, 0, "MyCanvas", 200, 200)) {
        Print("Canvas creation failed");
        return INIT_FAILED;
    }

    // Set background
    canvas.Erase(0xFF000000);  // Black background

    // Draw something
    canvas.TextOut(10, 10, "Hello MQL5!", 0xFFFFFFFF);

    // Update display
    canvas.Update();

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    canvas.Destroy();
}
```

### Drawing Primitives

#### Lines and Shapes

```mql5
void DrawShapes() {
    // Fill background
    canvas.Erase(clrBlack);

    // Draw line
    canvas.Line(10, 10, 100, 100, clrWhite);

    // Draw rectangle (outlined)
    canvas.Rectangle(120, 10, 200, 80, clrRed);

    // Draw filled rectangle
    canvas.FillRectangle(10, 120, 100, 180, clrBlue);

    // Draw circle (outlined)
    canvas.Circle(150, 150, 30, clrGreen);

    // Draw filled circle
    canvas.FilledCircle(250, 150, 30, clrYellow);

    canvas.Update();
}
```

#### Text

```mql5
void DrawText() {
    canvas.Erase(clrBlack);

    // Simple text
    canvas.TextOut(10, 10, "Simple Text", clrWhite);

    // Text with font
    canvas.FontSet("Arial", 14);
    canvas.TextOut(10, 40, "Arial 14pt", clrWhite);

    // Text with color
    canvas.TextOut(10, 70, "Red Text", clrRed);
    canvas.TextOut(10, 100, "Green Text", clrGreen);
    canvas.TextOut(10, 130, "Blue Text", clrBlue);

    // Text attributes
    canvas.FontSet("Courier New", 12, FW_BOLD);
    canvas.TextOut(10, 160, "Bold Courier", clrYellow);

    canvas.Update();
}
```

#### Pixels

```mql5
void DrawPixelDemo() {
    canvas.Erase(clrBlack);

    // Draw single pixel
    canvas.PixelSet(10, 10, clrWhite);

    // Draw line using pixels
    for(int i = 0; i < 100; i++) {
        canvas.PixelSet(20 + i, 20, clrRed);
        canvas.PixelSet(20 + i, 30, clrGreen);
        canvas.PixelSet(20 + i, 40, clrBlue);
    }

    // Get pixel color
    uint color = canvas.PixelGet(25, 25);
    Print("Color at (25, 25): ", color);

    canvas.Update();
}
```

### Advanced Drawing

#### Gradients

```mql5
void DrawGradient() {
    canvas.Erase(clrBlack);

    // Horizontal gradient
    for(int x = 0; x < 200; x++) {
        uint color = (uint)(x * 255 / 200);
        canvas.Line(x, 10, x, 50, ARGB(255, color, 0, 255 - color));
    }

    // Vertical gradient
    for(int y = 0; y < 100; y++) {
        uint color = (uint)(y * 255 / 100);
        canvas.Line(10, 60 + y, 210, 60 + y, ARGB(255, 255 - color, color, 0));
    }

    canvas.Update();
}
```

#### Polygons

```mql5
void DrawPolygon() {
    canvas.Erase(clrBlack);

    // Triangle points
    int x1 = 100, y1 = 20;
    int x2 = 50, y2 = 100;
    int x3 = 150, y3 = 100;

    // Draw triangle
    canvas.Polygon(new int[3]{x1, x2, x3}, new int[3]{y1, y2, y3}, 3, clrCyan);
    canvas.PolygonFill(new int[3]{x1, x2, x3}, new int[3]{y1, y2, y3}, 3, clrBlue);

    canvas.Update();
}
```

#### Rounded Rectangle

```mql5
void DrawRoundedRect(int x, int y, int width, int height, int radius, uint color) {
    // Draw lines
    canvas.Line(x + radius, y, x + width - radius, y, color);  // Top
    canvas.Line(x + radius, y + height, x + width - radius, y + height, color);  // Bottom
    canvas.Line(x, y + radius, x, y + height - radius, color);  // Left
    canvas.Line(x + width, y + radius, x + width, y + height - radius, color);  // Right

    // Draw corners (as arcs using circles)
    canvas.FilledCircle(x + radius, y + radius, radius, color);
    canvas.FilledCircle(x + width - radius, y + radius, radius, color);
    canvas.FilledCircle(x + radius, y + height - radius, radius, color);
    canvas.FilledCircle(x + width - radius, y + height - radius, radius, color);
}
```

### Image Operations

#### Loading and Displaying Images

```mql5
void LoadAndDisplayImage() {
    // Create canvas
    canvas.CreateBitmapLabel(0, 0, "ImageCanvas", 400, 300);

    // Load image
    string imageFile = "image.png";
    if(canvas.BitmapLoad(imageFile)) {
        canvas.Update();
    } else {
        Print("Failed to load image");
    }
}
```

#### Saving Canvas

```mql5
void SaveCanvas() {
    // Draw something
    canvas.Erase(clrBlue);
    canvas.TextOut(10, 10, "Saved Canvas", clrWhite);
    canvas.Update();

    // Save to file
    if(canvas.BitmapSave("saved_image.png")) {
        Print("Canvas saved successfully");
    }
}
```

#### Copying Between Canvases

```mql5
void CopyCanvas() {
    CCanvas sourceCanvas, destCanvas;

    sourceCanvas.CreateBitmapLabel(0, 0, "Source", 200, 200);
    destCanvas.CreateBitmapLabel(0, 0, "Dest", 200, 200);

    // Draw on source
    sourceCanvas.Erase(clrRed);
    sourceCanvas.Circle(100, 100, 50, clrWhite);
    sourceCanvas.Update();

    // Copy to destination
    destCanvas.BitBlt(0, 0, 200, 200, sourceCanvas, 0, 0);
    destCanvas.Update();
}
```

### Color Utilities

```mql5
// ARGB color creation
void ColorUtilities() {
    uint black = ARGB(255, 0, 0, 0);     // Fully opaque black
    uint red = ARGB(255, 255, 0, 0);     // Fully opaque red
    uint green = ARGB(255, 0, 255, 0);   // Fully opaque green
    uint blue = ARGB(255, 0, 0, 255);    // Fully opaque blue
    uint transparent = ARGB(128, 255, 255, 255);  // 50% transparent white

    // Color to string
    string colorStr = ColorToString(red);
    Print("Red color: ", colorStr);

    // String to color
    uint color = StringToColor("clrRed");
    Print("Parsed color: ", color);
}
```

## Custom Chart Visualizations

### Custom Candlestick Chart

```mql5
void DrawCandlesticks(int startX, int startY, int width, int height) {
    canvas.Erase(clrBlack);

    MqlRates rates[];
    CopyRates(Symbol(), Period(), 0, 20, rates);

    double minPrice = rates[0].low;
    double maxPrice = rates[0].high;

    // Find price range
    for(int i = 1; i < ArraySize(rates); i++) {
        if(rates[i].low < minPrice) minPrice = rates[i].low;
        if(rates[i].high > maxPrice) maxPrice = rates[i].high;
    }

    double priceRange = maxPrice - minPrice;
    int candleWidth = width / ArraySize(rates);

    // Draw candles
    for(int i = 0; i < ArraySize(rates); i++) {
        int x = startX + i * candleWidth;

        // Scale prices to canvas
        int highY = (int)(startY + height - (rates[i].high - minPrice) / priceRange * height);
        int lowY = (int)(startY + height - (rates[i].low - minPrice) / priceRange * height);
        int openY = (int)(startY + height - (rates[i].open - minPrice) / priceRange * height);
        int closeY = (int)(startY + height - (rates[i].close - minPrice) / priceRange * height);

        uint color = (rates[i].close >= rates[i].open) ? clrLime : clrRed;

        // Draw wick
        canvas.Line(x + candleWidth / 2, highY, x + candleWidth / 2, lowY, color);

        // Draw body
        if(rates[i].close == rates[i].open) {
            canvas.Line(x + 2, openY, x + candleWidth - 2, openY, color);
        } else {
            canvas.FillRectangle(x + 2, MathMin(openY, closeY),
                               x + candleWidth - 2, MathMax(openY, closeY), color);
        }
    }

    canvas.Update();
}
```

### Custom Line Chart

```mql5
void DrawLineChart(int startX, int startY, int width, int height) {
    canvas.Erase(clrBlack);

    double close[];
    CopyClose(Symbol(), Period(), 0, 50, close);

    double minVal = close[ArraySize(close) - 1];
    double maxVal = close[ArraySize(close) - 1];

    for(int i = 0; i < ArraySize(close); i++) {
        if(close[i] < minVal) minVal = close[i];
        if(close[i] > maxVal) maxVal = close[i];
    }

    double range = maxVal - minVal;

    // Draw line
    for(int i = 0; i < ArraySize(close) - 1; i++) {
        int x1 = startX + i * width / ArraySize(close);
        int y1 = (int)(startY + height - (close[i] - minVal) / range * height);
        int x2 = startX + (i + 1) * width / ArraySize(close);
        int y2 = (int)(startY + height - (close[i + 1] - minVal) / range * height);

        canvas.Line(x1, y1, x2, y2, clrCyan);
    }

    // Draw dots at data points
    for(int i = 0; i < ArraySize(close); i++) {
        int x = startX + i * width / ArraySize(close);
        int y = (int)(startY + height - (close[i] - minVal) / range * height);
        canvas.FilledCircle(x, y, 3, clrYellow);
    }

    canvas.Update();
}
```

## Interactive Graphics

### Dashboard Panel

```mql5
#include <Controls/Dialog.mqh>
#include <Controls/Label.mqh>

CDialog *dashboard;

int OnInit() {
    // Create dashboard
    dashboard = new CDialog();
    if(!dashboard.Create(0, 0, "Dashboard", 0, 0, 300, 200)) {
        delete dashboard;
        return INIT_FAILED;
    }

    // Add label
    CLabel *label = new CLabel();
    label.Create(0, "PriceLabel", 10, 10, 200, 20);
    label.Text("Price: " + DoubleToString(SymbolInfoDouble(Symbol(), SYMBOL_BID), 5));
    dashboard.Add(label);

    // Show dashboard
    dashboard.Run();

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete dashboard;
}

void OnTick() {
    if(dashboard != NULL) {
        // Update price label
        CLabel *label = (CLabel*)dashboard.Get("PriceLabel");
        if(label != NULL) {
            label.Text("Price: " + DoubleToString(SymbolInfoDouble(Symbol(), SYMBOL_BID), 5));
        }
    }
}
```

### Clickable Canvas

```mql5
#property indicator_chart_window

CCanvas canvas;
bool canvasClicked = false;

int OnInit() {
    canvas.CreateBitmapLabel(0, 0, "ClickableCanvas", 200, 100);
    canvas.Erase(clrNavy);
    canvas.TextOut(50, 40, "Click Me!", clrWhite);
    canvas.Update();

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    canvas.Destroy();
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam) {
    if(id == CHARTEVENT_OBJECT_CLICKED) {
        if(sparam == "ClickableCanvas") {
            canvasClicked = !canvasClicked;

            if(canvasClicked) {
                canvas.Erase(clrLime);
                canvas.TextOut(50, 40, "Clicked!", clrBlack);
            } else {
                canvas.Erase(clrNavy);
                canvas.TextOut(50, 40, "Click Me!", clrWhite);
            }
            canvas.Update();
        }
    }
}
```

## Performance Tips

1. **Minimize Update() calls**: Only call Update() after all drawing is complete
2. **Use off-screen canvas**: Draw to off-screen canvas, then copy to main canvas
3. **Batch operations**: Group similar drawing operations
4. **Resize carefully**: Frequent canvas resizing is expensive
5. **Clean up**: Always destroy canvas in OnDeinit()

## Complete Example: Real-Time Price Monitor

```mql5
#property indicator_chart_window
#property indicator_plots 0

#include <Graphics/Graphic.mqh>

CCanvas canvas;
double priceHistory[100];

int OnInit() {
    ArrayInitialize(priceHistory, 0);

    canvas.CreateBitmapLabel(0, 0, "PriceMonitor", 400, 150);
    canvas.Position(10, 30);

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    canvas.Destroy();
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[]) {

    // Update on new tick
    static datetime lastTick = 0;
    if(time[0] == lastTick) return rates_total;
    lastTick = time[0];

    // Shift history
    ArrayCopy(priceHistory, priceHistory, 1, 0, 99);
    priceHistory[0] = close[0];

    // Draw monitor
    DrawPriceMonitor();

    return rates_total;
}

void DrawPriceMonitor() {
    canvas.Erase(clrBlack);

    // Draw title
    canvas.FontSet("Arial", 12, FW_BOLD);
    canvas.TextOut(10, 5, Symbol() + " Price Monitor", clrYellow);

    // Draw current price
    canvas.FontSet("Arial", 16, FW_BOLD);
    uint priceColor = (priceHistory[0] >= priceHistory[1]) ? clrLime : clrRed;
    canvas.TextOut(10, 30, DoubleToString(priceHistory[0], 5), priceColor);

    // Draw price history graph
    double minVal = priceHistory[0];
    double maxVal = priceHistory[0];

    for(int i = 0; i < 100; i++) {
        if(priceHistory[i] == 0) break;
        if(priceHistory[i] < minVal) minVal = priceHistory[i];
        if(priceHistory[i] > maxVal) maxVal = priceHistory[i];
    }

    double range = maxVal - minVal;
    if(range == 0) range = 0.0001;

    int graphY = 80;
    int graphHeight = 50;
    int graphWidth = 380;

    // Draw grid lines
    canvas.Line(10, graphY, 10 + graphWidth, graphY, clrGray);
    canvas.Line(10, graphY + graphHeight, 10 + graphWidth, graphY + graphHeight, clrGray);

    // Draw price line
    for(int i = 0; i < 99; i++) {
        if(priceHistory[i] == 0 || priceHistory[i + 1] == 0) break;

        int x1 = 10 + (99 - i) * graphWidth / 100;
        int y1 = (int)(graphY + graphHeight - (priceHistory[i] - minVal) / range * graphHeight);
        int x2 = 10 + (99 - (i + 1)) * graphWidth / 100;
        int y2 = (int)(graphY + graphHeight - (priceHistory[i + 1] - minVal) / range * graphHeight);

        canvas.Line(x1, y1, x2, y2, clrCyan);
    }

    // Draw current price dot
    int lastX = 10;
    int lastY = (int)(graphY + graphHeight - (priceHistory[0] - minVal) / range * graphHeight);
    canvas.FilledCircle(lastX, lastY, 3, clrYellow);

    canvas.Update();
}
```

## See Also

- [Controls](controls.md) - UI components
- [Chart Objects](chart_objects.md) - Drawing on charts
- [Custom Indicators](indicators.md) - Indicator development
