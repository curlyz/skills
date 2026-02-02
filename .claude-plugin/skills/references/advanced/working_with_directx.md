# Working with DirectX in MQL5

MQL5 provides DirectX integration for high-performance 2D and 3D graphics rendering directly on MetaTrader 5 charts.

## Overview

DirectX in MQL5 enables:
- **High-performance rendering** - GPU-accelerated graphics
- **Custom visualizations** - Advanced chart types
- **3D graphics** - Three-dimensional data visualization
- **Animations** - Smooth graphical effects
- **Off-screen rendering** - Complex image processing

**Note:** DirectX features require Windows platform and compatible GPU.

## DirectX Initialization

### Basic Setup

```mql5
#include <Graphics/Graphic.mqh>

// DirectX device
CDXDispatcher *dxDevice;
CDXImage *dxImage;

int OnInit() {
    // Create DirectX device
    dxDevice = new CDXDispatcher();

    if(!dxDevice.Create(ChartID())) {
        Print("DirectX initialization failed");
        delete dxDevice;
        return INIT_FAILED;
    }

    Print("DirectX initialized successfully");
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete dxImage;
    delete dxDevice;
}
```

## 2D Graphics

### Drawing Primitives

```mql5
void Draw2DGraphics() {
    if(dxDevice == NULL) return;

    // Begin drawing
    dxDevice.BeginScene();

    // Clear screen
    dxDevice.Clear(clrBlack);

    // Draw line
    CDXVector2 p1(100, 100);
    CDXVector2 p2(300, 300);
    dxDevice.DrawLine(p1, p2, clrWhite, 2);

    // Draw rectangle
    CDXRect rect(50, 50, 200, 150);
    dxDevice.DrawRectangle(rect, clrBlue, 2);

    // Draw filled rectangle
    dxDevice.FillRectangle(rect, clrBlue);

    // Draw circle
    CDXVector2 center(250, 250);
    dxDevice.DrawCircle(center, 50, clrRed, 2);

    // Draw text
    dxDevice.DrawText("Hello DirectX!", CDXVector2(100, 100), clrYellow, "Arial", 20);

    // End drawing
    dxDevice.EndScene();
    dxDevice.Present();
}
```

### Custom Visualization

```mql5
void DrawPriceChart() {
    if(dxDevice == NULL) return;

    dxDevice.BeginScene();
    dxDevice.Clear(clrBlack);

    // Get price data
    double close[];
    int bars = CopyClose(Symbol(), Period(), 0, 100, close);

    if(bars > 0) {
        // Find range
        double minPrice = close[0];
        double maxPrice = close[0];
        for(int i = 1; i < bars; i++) {
            if(close[i] < minPrice) minPrice = close[i];
            if(close[i] > maxPrice) maxPrice = close[i];
        }

        double range = maxPrice - minPrice;

        // Draw line chart
        for(int i = 0; i < bars - 1; i++) {
            double x1 = i * 800.0 / bars;
            double y1 = 600 - (close[i] - minPrice) / range * 600;
            double x2 = (i + 1) * 800.0 / bars;
            double y2 = 600 - (close[i + 1] - minPrice) / range * 600;

            dxDevice.DrawLine(CDXVector2(x1, y1), CDXVector2(x2, y2), clrCyan, 2);
        }
    }

    dxDevice.EndScene();
    dxDevice.Present();
}
```

## 3D Graphics

### Basic 3D Rendering

```mql5
void Draw3DScene() {
    if(dxDevice == NULL) return;

    dxDevice.BeginScene();
    dxDevice.Clear(clrBlack);

    // Set up 3D camera
    CDXVector3 cameraPos(0, 0, -5);
    CDXVector3 cameraTarget(0, 0, 0);
    CDXVector3 cameraUp(0, 1, 0);

    dxDevice.SetCamera(cameraPos, cameraTarget, cameraUp);

    // Create 3D cube vertices
    CDXVector3 vertices[] = {
        CDXVector3(-1, -1, -1), CDXVector3( 1, -1, -1),
        CDXVector3( 1,  1, -1), CDXVector3(-1,  1, -1),
        CDXVector3(-1, -1,  1), CDXVector3( 1, -1,  1),
        CDXVector3( 1,  1,  1), CDXVector3(-1,  1,  1)
    };

    // Draw cube faces
    uint faces[] = {0xFFFFFFFF, 0xFF00FF00, 0xFF0000FF};

    for(int i = 0; i < 3; i++) {
        CDXVector3 triangle[3];
        triangle[0] = vertices[i * 2];
        triangle[1] = vertices[(i * 2 + 1) % 8];
        triangle[2] = vertices[(i * 2 + 2) % 8];

        dxDevice.DrawTriangle(triangle, faces[i]);
    }

    dxDevice.EndScene();
    dxDevice.Present();
}
```

### 3D Surface Plot

```mql5
void DrawSurfacePlot() {
    if(dxDevice == NULL) return;

    dxDevice.BeginScene();
    dxDevice.Clear(clrBlack);

    // Set camera
    CDXVector3 cameraPos(10, 10, -10);
    CDXVector3 cameraTarget(0, 0, 0);
    CDXVector3 cameraUp(0, 1, 0);
    dxDevice.SetCamera(cameraPos, cameraTarget, cameraUp);

    // Generate grid
    const int gridSize = 20;
    for(int x = 0; x < gridSize - 1; x++) {
        for(int z = 0; z < gridSize - 1; z++) {
            // Calculate height based on function
            double h1 = sin(x * 0.5) * cos(z * 0.5);
            double h2 = sin((x + 1) * 0.5) * cos(z * 0.5);
            double h3 = sin((x + 1) * 0.5) * cos((z + 1) * 0.5);
            double h4 = sin(x * 0.5) * cos((z + 1) * 0.5);

            // Create quad as two triangles
            CDXVector3 v1(x * 0.5, h1, z * 0.5);
            CDXVector3 v2((x + 1) * 0.5, h2, z * 0.5);
            CDXVector3 v3((x + 1) * 0.5, h3, (z + 1) * 0.5);
            CDXVector3 v4(x * 0.5, h4, (z + 1) * 0.5);

            // Color based on height
            uint color = ARGB(255, (uchar)(h1 * 127 + 128), 0, (uchar)((1 - h1) * 127 + 128));

            dxDevice.DrawTriangle(v1, v2, v3, color);
            dxDevice.DrawTriangle(v1, v3, v4, color);
        }
    }

    dxDevice.EndScene();
    dxDevice.Present();
}
```

## Shaders and Effects

### Using Custom Shaders

```mql5
// Note: MQL5 DirectX support is limited compared to native DirectX
// Complex shaders typically require external DLL integration

void ApplyEffect() {
    if(dxDevice == NULL) return;

    dxDevice.BeginScene();

    // Enable alpha blending
    dxDevice.SetRenderState(D3DRS_ALPHABLENDENABLE, TRUE);
    dxDevice.SetRenderState(D3DRS_SRCBLEND, D3DBLEND_SRCALPHA);
    dxDevice.SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);

    // Draw with transparency
    CDXRect rect(100, 100, 300, 300);
    uint transparentColor = ARGB(128, 255, 0, 0);  // 50% transparent red
    dxDevice.FillRectangle(rect, transparentColor);

    dxDevice.EndScene();
    dxDevice.Present();
}
```

## Animation

### Rotating 3D Object

```mql5
double rotationAngle = 0;

void OnTimer() {
    rotationAngle += 0.02;
    if(rotationAngle > 2 * M_PI) rotationAngle = 0;

    DrawRotatingCube();
}

void DrawRotatingCube() {
    if(dxDevice == NULL) return;

    dxDevice.BeginScene();
    dxDevice.Clear(clrBlack);

    // Set camera
    CDXVector3 cameraPos(0, 2, -5);
    CDXVector3 cameraTarget(0, 0, 0);
    CDXVector3 cameraUp(0, 1, 0);
    dxDevice.SetCamera(cameraPos, cameraTarget, cameraUp);

    // Create rotation matrix
    double cosA = cos(rotationAngle);
    double sinA = sin(rotationAngle);

    // Rotated cube vertices
    CDXVector3 vertices[8];
    CDXVector3 originalVertices[] = {
        CDXVector3(-1, -1, -1), CDXVector3( 1, -1, -1),
        CDXVector3( 1,  1, -1), CDXVector3(-1,  1, -1),
        CDXVector3(-1, -1,  1), CDXVector3( 1, -1,  1),
        CDXVector3( 1,  1,  1), CDXVector3(-1,  1,  1)
    };

    // Apply rotation
    for(int i = 0; i < 8; i++) {
        double x = originalVertices[i].x;
        double y = originalVertices[i].y;

        vertices[i].x = x * cosA - y * sinA;
        vertices[i].y = x * sinA + y * cosA;
        vertices[i].z = originalVertices[i].z;
    }

    // Draw edges
    uint color = clrCyan;
    dxDevice.DrawLine(vertices[0], vertices[1], color, 2);
    dxDevice.DrawLine(vertices[1], vertices[2], color, 2);
    dxDevice.DrawLine(vertices[2], vertices[3], color, 2);
    dxDevice.DrawLine(vertices[3], vertices[0], color, 2);

    dxDevice.DrawLine(vertices[4], vertices[5], color, 2);
    dxDevice.DrawLine(vertices[5], vertices[6], color, 2);
    dxDevice.DrawLine(vertices[6], vertices[7], color, 2);
    dxDevice.DrawLine(vertices[7], vertices[4], color, 2);

    dxDevice.DrawLine(vertices[0], vertices[4], color, 2);
    dxDevice.DrawLine(vertices[1], vertices[5], color, 2);
    dxDevice.DrawLine(vertices[2], vertices[6], color, 2);
    dxDevice.DrawLine(vertices[3], vertices[7], color, 2);

    dxDevice.EndScene();
    dxDevice.Present();
}
```

## Complete Example: Real-time 3D Surface

```mql5
//+------------------------------------------------------------------+
//| 3D Surface Visualization                                         |
//+------------------------------------------------------------------+
#property indicator_chart_window
#property indicator_plots 0

#include <Graphics/Graphic.mqh>

CDXDispatcher *dxDevice = NULL;
double rotation = 0;

int OnInit() {
    // Create DirectX device
    dxDevice = new CDXDispatcher();

    if(!dxDevice.Create(ChartID())) {
        Print("DirectX initialization failed");
        delete dxDevice;
        return INIT_FAILED;
    }

    // Set up animation timer
    EventSetTimer(50);  // 20 FPS

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    EventKillTimer();
    delete dxDevice;
}

void OnTimer() {
    rotation += 0.01;
    if(rotation > 2 * M_PI) rotation = 0;

    DrawSurface();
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
    // Redraw on price update
    DrawSurface();
    return rates_total;
}

//+------------------------------------------------------------------+
//| Draw 3D surface                                                  |
//+------------------------------------------------------------------+
void DrawSurface() {
    if(dxDevice == NULL) return;

    dxDevice.BeginScene();
    dxDevice.Clear(clrBlack);

    // Set camera
    CDXVector3 cameraPos(15 * cos(rotation), 10, 15 * sin(rotation));
    CDXVector3 cameraTarget(0, 0, 0);
    CDXVector3 cameraUp(0, 1, 0);
    dxDevice.SetCamera(cameraPos, cameraTarget, cameraUp);

    // Get price data
    double prices[];
    int bars = CopyClose(Symbol(), Period(), 0, 30, prices);

    if(bars > 0) {
        const int gridSize = (int)sqrt(bars);

        // Normalize prices
        double minPrice = prices[0], maxPrice = prices[0];
        for(int i = 1; i < bars; i++) {
            if(prices[i] < minPrice) minPrice = prices[i];
            if(prices[i] > maxPrice) maxPrice = prices[i];
        }
        double range = maxPrice - minPrice;
        if(range == 0) range = 1;

        // Draw surface grid
        for(int x = 0; x < gridSize - 1; x++) {
            for(int z = 0; z < gridSize - 1; z++) {
                int i = x * gridSize + z;
                if(i + gridSize + 1 >= bars) break;

                double h1 = (prices[i] - minPrice) / range;
                double h2 = (prices[i + 1] - minPrice) / range;
                double h3 = (prices[i + gridSize + 1] - minPrice) / range;
                double h4 = (prices[i + gridSize] - minPrice) / range;

                // Scale and position
                CDXVector3 v1(x - gridSize/2, h1 * 3, z - gridSize/2);
                CDXVector3 v2(x + 1 - gridSize/2, h2 * 3, z - gridSize/2);
                CDXVector3 v3(x + 1 - gridSize/2, h3 * 3, z + 1 - gridSize/2);
                CDXVector3 v4(x - gridSize/2, h4 * 3, z + 1 - gridSize/2);

                // Color based on height
                uchar r = (uchar)(h1 * 255);
                uchar g = (uchar)((1 - h1) * 255);
                uchar b = 128;
                uint color = ARGB(255, r, g, b);

                // Draw quad as two triangles
                dxDevice.DrawTriangle(v1, v2, v3, color);
                dxDevice.DrawTriangle(v1, v3, v4, color);
            }
        }
    }

    // Add title
    dxDevice.DrawText("3D Price Surface", CDXVector2(10, 10), clrWhite, "Arial", 16);

    dxDevice.EndScene();
    dxDevice.Present();
}
```

## Performance Optimization

1. **Use buffer updates** - Only update changed vertices
2. **Batch operations** - Group similar drawing calls
3. **Reduce state changes** - Minimize render state changes
4. **Level of detail** - Use simpler models for distant objects
5. **Culling** - Don't draw off-screen objects

## Hardware Requirements

- **Windows OS** - DirectX support is Windows-only
- **GPU** - DirectX 9.0c compatible or higher
- **Drivers** - Updated graphics drivers recommended
- **Memory** - Sufficient GPU memory for textures and buffers

## Limitations

- **Platform** - Windows only
- **Complexity** - Limited compared to native DirectX/C++
- **Shaders** - Limited shader language support
- **Debugging** - Difficult to debug graphics issues

## See Also

- [Canvas](graphics.md) - 2D graphics without DirectX
- [OpenCL](working_with_opencl.md) - GPU computing
- [MQL5 Graphics](https://www.mql5.com/en/articles/19) - Official documentation
