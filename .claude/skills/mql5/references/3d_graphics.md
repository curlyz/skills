---
title: 3D Graphics - MQL5 Standard Library
description: Classes for three-dimensional graphics development using DirectX in MetaTrader 5
source: https://www.mql5.com/en/docs/standardlibrary/3dgraphics
category: Standard Library
tags:
  - 3d graphics
  - directx
  - canvas3d
  - visualization
  - graphics
created: 2026-02-01
---

# 3D Graphics

## Table of Contents
- [Overview](#overview)
- [Getting Started](#getting-started)
- [Classes](#classes)
- [Related Resources](#related-resources)

## Overview

The 3D Graphics section provides classes for three-dimensional graphics development in MetaTrader 5. These classes are built on top of DirectX functions and enable developers to create sophisticated 3D visualizations directly in MQL5 applications.

The core class `CCanvas3D` serves as the foundation for 3D graphics operations, providing:

- **Camera Management**: Control viewport and perspective settings
- **Lighting Control**: Manage light sources and illumination effects
- **Resource Management**: Handle textures, shaders, vertex buffers, index buffers, and shader parameters

## Getting Started

Before diving into the 3D graphics classes, it's highly recommended to read the comprehensive article:
**[How to create 3D graphics using DirectX in MetaTrader 5](https://www.mql5.com/en/articles)**

This article covers:
- Basic concepts of 3D graphics in MetaTrader 5
- DirectX integration
- Step-by-step examples
- Best practices and optimization techniques

## Classes

### CCanvas3D

The base class for 3D graphics operations in MQL5.

**Key Capabilities:**
- Camera positioning and movement
- Light source management
- Texture handling
- Shader compilation and execution
- Vertex and index buffer management
- Shader parameter binding

**Typical Usage Pattern:**

```mql5
#include <Graphics\Graphics.mqh>

// Create canvas
CCanvas3D canvas;

// Initialize with chart dimensions
if(!canvas.Create("My3DScene", 0, 0, 500, 400))
{
    Print("Failed to create 3D canvas");
    return;
}

// Set up camera
canvas.ViewPosition(vec3(0.0, 0.0, 5.0));  // Position
canvas.ViewTarget(vec3(0.0, 0.0, 0.0));    // Look at point

// Add lighting
canvas.LightCreate(0, vec3(1.0, 1.0, 1.0), 1.0);

// Render scene
canvas.Render();
```

### Scene Objects

The library includes pre-built classes for common 3D objects:

#### 1. Box
A basic rectangular prism/box primitive.

**Use Cases:**
- Building blocks
- Container visualization
- Volume representation

#### 2. 3D Surface
Creates a three-dimensional surface from user data.

**Use Cases:**
- Market data visualization
- Mathematical function plotting
- Topographical maps

**Example:**
```mql5
// Create surface from data array
double data[100][100];
// ... fill data ...

C3DSurface surface;
surface.CreateFromData(data, 100, 100);
surface.SetColor(clrBlue);
canvas.AddObject(surface);
```

#### 3. Mesh/Arbitrary Grid
Flexible mesh class for custom geometries.

**Use Cases:**
- Custom shapes
- Imported 3D models
- Complex visualizations

**Example:**
```mql5
CMesh mesh;

// Define vertices
vec3 vertices[8];
vertices[0] = vec3(-1, -1, -1);
vertices[1] = vec3(1, -1, -1);
// ... more vertices ...

// Define indices (triangles)
uint indices[36];
// ... triangle definitions ...

mesh.Create(vertices, indices);
canvas.AddObject(mesh);
```

## Resource Management

### Textures
```mql5
uint texture_id = canvas.TextureCreate("texture.png");
canvas.TextureBind(texture_id, 0);
```

### Shaders
```mql5
// Load and compile shader
uint shader_id = canvas.ShaderCreate(vert_shader_code, frag_shader_code);

// Set shader parameters
canvas.ShaderParameterSet(shader_id, "param_name", param_value);
```

### Vertex Buffers
```mql5
// Create vertex buffer
uint vbo = canvas.VertexBufferCreate(vertices, ArraySize(vertices));

// Bind for rendering
canvas.VertexBufferBind(vbo);
```

## Related Documentation

- [Object Functions](/references/object_functions.md) - 2D object manipulation
- [Chart Constants](/references/chart_constants.md) - Chart-related constants
- [Common Functions](/references/common_functions.md) - Utility functions

## See Also

- [DirectX Functions in MQL5](https://www.mql5.com/en/docs)
- [Graphics Articles](https://www.mql5.com/en/articles)
- [Canvas Class Documentation](https://www.mql5.com/en/docs)

---

**Source:** [MQL5 Documentation - 3D Graphics](https://www.mql5.com/en/docs/standardlibrary/3dgraphics)

**Last Updated:** 2026-02-01
