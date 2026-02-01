---
title: ONNX Models
source: https://www.mql5.com/en/docs/onnx
fetched: 2025-02-01
category: Advanced
---

# ONNX Models

## Table of Contents
- [Overview](#overview)
- [ONNX Overview](#onnx-overview)
- [Available Functions](#available-functions)
- [Model Integration Workflow](#model-integration-workflow)
- [Use Cases](#use-cases)
- [See Also](#see-also)

## Overview

ONNX (Open Neural Network Exchange) is an open-source format for machine learning models. This project has several major advantages for integrating ML models into trading strategies.

## Documentation Content

### ONNX Overview

ONNX (Open Neural Network Exchange) is an open-source format for machine learning models. This project has several major advantages:

- **Industry Support**: ONNX is supported by large companies such as Microsoft, Facebook, Amazon and other partners
- **Format Conversion**: Its open format enables format conversions between different machine learning toolkits, while Microsoft's ONNXMLTools allows converting models to the ONNX format
- **Automatic Type Conversion**: MQL5 provides automatic data type conversion for model inputs and outputs if the passed parameter type does not match the model
- **Wide Framework Support**: ONNX models can be created using various machine learning tools. They are currently supported in Caffe2, Microsoft Cognitive Toolkit, MXNet, PyTorch and OpenCV. Interfaces for other popular frameworks and libraries are also available
- **Trading Integration**: With the MQL5 language, you can implement an ONNX model in a trading strategy and use it along with all the advantages of the MetaTrader 5 platform for efficient operations in the financial markets
- **Backtesting**: Before running a model for live trading, you can test the model behavior on historical data in the Strategy Tester, without using third-party tools

### Available Functions

| Function | Action |
| --- | --- |
| OnnxCreate | Create an ONNX session, loading a model from an *.onnx file |
| OnnxCreateFromBuffer | Create an ONNX session, loading a model from a data array |
| OnnxRelease | Close an ONNX session |
| OnnxRun | Run an ONNX model |
| OnnxGetInputCount | Get the number of inputs in an ONNX model |
| OnnxGetOutputCount | Get the number of outputs in an ONNX model |
| OnnxGetInputName | Get the name of a model's input by index |
| OnnxGetOutputName | Get the name of a model's output by index |
| OnnxGetInputTypeInfo | Get the description of the input type from the model |
| OnnxGetOutputTypeInfo | Get the description of the output type from the model |
| OnnxSetInputShape | Set the shape of a model's input data by index |
| OnnxSetOutputShape | Set the shape of a model's output data by index |

### Model Integration Workflow

1. **Convert Model**: Convert your trained ML model to ONNX format using ONNXMLTools or framework-specific exporters
2. **Load Model**: Use `OnnxCreate` or `OnnxCreateFromBuffer` to load the model in MQL5
3. **Prepare Data**: Set input shapes using `OnnxSetInputShape`
4. **Run Inference**: Execute model using `OnnxRun`
5. **Process Results**: Extract outputs using type-specific getters

### Use Cases

- Price prediction using neural networks
- Signal classification with machine learning
- Anomaly detection in market data
- Feature extraction for trading strategies
- Sentiment analysis integration

## See Also

- [Matrix and Vector Methods](matrix_and_vector_methods.md) - Math operations
- [Python Integration](python_integration.md) - ML workflows
- [Working with OpenCL](working_with_opencl.md) - GPU computing

**Official Documentation:** [MQL5 ONNX Models](https://www.mql5.com/en/docs/onnx)