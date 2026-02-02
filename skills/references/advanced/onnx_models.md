# ONNX Models in MQL5

MQL5 provides ONNX (Open Neural Network Exchange) runtime integration, enabling you to run machine learning models trained in frameworks like PyTorch, TensorFlow, and scikit-learn directly in MetaTrader 5.

## Overview

ONNX Runtime in MQL5:
- **Cross-platform models** - Run models from various ML frameworks
- **GPU/CPU inference** - Flexible execution options
- **Real-time predictions** - Fast inference for trading decisions
- **No external dependencies** - Built-in ONNX runtime
- **Production ready** - Optimized for performance

**Use cases:**
- Price prediction
- Signal classification
- Anomaly detection
- Sentiment analysis
- Pattern recognition

## System Requirements

- **MetaTrader 5** build 2615 or higher
- **ONNX Runtime** - Built into MQL5
- **Model file** - `.onnx` format

## Basic ONNX Usage

### Model Preparation

```python
# Example: Export PyTorch model to ONNX
import torch
import torch.nn as nn

class SimpleNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.fc1 = nn.Linear(10, 20)
        self.fc2 = nn.Linear(20, 1)
        self.relu = nn.ReLU()

    def forward(self, x):
        x = self.relu(self.fc1(x))
        x = self.fc2(x)
        return x

# Create and export
model = SimpleNet()
model.eval()

dummy_input = torch.randn(1, 10)
torch.onnx.export(model, dummy_input, "model.onnx",
                  input_names=['input'],
                  output_names=['output'],
                  dynamic_axes={'input': {0: 'batch_size'},
                               'output': {0: 'batch_size'}})
```

### Loading and Running Model

```mql5
#include <Trade/Trade.mqh>

// ONNX handles
long onnxHandle;
long onnxSession[];

//+------------------------------------------------------------------+
//| Initialize ONNX runtime                                         |
//+------------------------------------------------------------------+
bool InitONNX() {
    // Create ONNX runtime
    onnxHandle = OnnxCreate();

    if(onnxHandle == INVALID_HANDLE) {
        Print("Failed to create ONNX runtime");
        return false;
    }

    // Check available execution providers
    int deviceCount = OnnxGetDeviceCount(onnxHandle, ONNX_DEVICE_TYPE_CPU);
    Print("CPU devices: ", deviceCount);

    deviceCount = OnnxGetDeviceCount(onnxHandle, ONNX_DEVICE_TYPE_GPU);
    Print("GPU devices: ", deviceCount);

    return true;
}

//+------------------------------------------------------------------+
//| Load ONNX model                                                  |
//+------------------------------------------------------------------+
bool LoadModel(string modelPath) {
    onnxSession = OnnxCreateSession(onnxHandle, modelPath);

    if(onnxSession == INVALID_HANDLE) {
        Print("Failed to load model: ", GetLastError());
        return false;
    }

    Print("Model loaded successfully");

    // Get model info
    long inputCount = OnnxGetInputCount(onnxSession);
    long outputCount = OnnxGetOutputCount(onnxSession);

    Print("Inputs: ", inputCount);
    Print("Outputs: ", outputCount);

    // Print input/output info
    for(long i = 0; i < inputCount; i++) {
        string name;
        long type, dimensions[];
        OnnxGetInputInfo(onnxSession, i, name, type, dimensions);
        Print("Input ", i, ": ", name, ", Type: ", type, ", Dims: ", ArraySize(dimensions));
    }

    return true;
}

//+------------------------------------------------------------------+
//| Run inference                                                    |
//+------------------------------------------------------------------+
double RunInference(double &features[]) {
    // Prepare input tensor
    long inputShape[] = {1, ArraySize(features)};
    float inputBuffer[];
    ArrayResize(inputBuffer, ArraySize(features));

    for(int i = 0; i < ArraySize(features); i++) {
        inputBuffer[i] = (float)features[i];
    }

    // Set input data
    if(!OnnxSetInputFloat(onnxSession, 0, inputBuffer, inputShape)) {
        Print("Failed to set input");
        return 0;
    }

    // Run inference
    if(!OnnxRun(onnxSession, 0)) {
        Print("Inference failed");
        return 0;
    }

    // Get output
    long outputShape[];
    float outputBuffer[];

    if(!OnnxGetOutputFloat(onnxSession, 0, outputBuffer, outputShape)) {
        Print("Failed to get output");
        return 0;
    }

    return (double)outputBuffer[0];
}

int OnInit() {
    if(!InitONNX()) return INIT_FAILED;
    if(!LoadModel("model.onnx")) return INIT_FAILED;
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    if(onnxSession != INVALID_HANDLE) {
        OnnxReleaseSession(onnxSession);
    }
    if(onnxHandle != INVALID_HANDLE) {
        OnnxRelease(onnxHandle);
    }
}
```

## Practical Examples

### Price Prediction Model

```mql5
//+------------------------------------------------------------------+
//| ONNX Price Prediction                                            |
//+------------------------------------------------------------------+
class CPricePredictor {
private:
    long m_onnxHandle;
    long m_session;
    int m_lookback;

public:
    CPricePredictor(int lookback = 20) : m_lookback(lookback) {
        m_onnxHandle = INVALID_HANDLE;
        m_session = INVALID_HANDLE;
    }

    ~CPricePredictor() {
        Release();
    }

    bool Init(string modelPath) {
        // Create runtime
        m_onnxHandle = OnnxCreate();
        if(m_onnxHandle == INVALID_HANDLE) return false;

        // Create session
        m_session = OnnxCreateSession(m_onnxHandle, modelPath);
        if(m_session == INVALID_HANDLE) return false;

        return true;
    }

    double Predict() {
        // Get historical prices
        double prices[];
        ArraySetAsSeries(prices, true);
        CopyClose(Symbol(), Period(), 0, m_lookback, prices);

        // Prepare features (normalized returns)
        double features[];
        ArrayResize(features, m_lookback);

        for(int i = 0; i < m_lookback - 1; i++) {
            features[i] = (prices[i + 1] - prices[i]) / prices[i];
        }
        features[m_lookback - 1] = 0;  // Current return (unknown)

        // Create input tensor
        float inputBuffer[];
        ArrayResize(inputBuffer, m_lookback);
        for(int i = 0; i < m_lookback; i++) {
            inputBuffer[i] = (float)features[i];
        }

        long inputShape[] = {1, m_lookback};

        // Set input and run
        if(!OnnxSetInputFloat(m_session, 0, inputBuffer, inputShape)) return 0;
        if(!OnnxRun(m_session, 0)) return 0;

        // Get prediction
        long outputShape[];
        float outputBuffer[];

        if(!OnnxGetOutputFloat(m_session, 0, outputBuffer, outputShape)) return 0;

        // Return predicted next return
        return (double)outputBuffer[0];
    }

    void Release() {
        if(m_session != INVALID_HANDLE) OnnxReleaseSession(m_session);
        if(m_onnxHandle != INVALID_HANDLE) OnnxRelease(m_onnxHandle);
    }
};

// Usage
CPricePredictor *predictor;

int OnInit() {
    predictor = new CPricePredictor(50);

    if(!predictor.Init("price_predictor.onnx")) {
        Print("Failed to initialize predictor");
        delete predictor;
        return INIT_FAILED;
    }

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete predictor;
}

void OnTick() {
    static datetime lastPrediction = 0;

    // Predict every hour
    if(TimeCurrent() - lastPrediction > PeriodSeconds(PERIOD_H1)) {
        double predictedReturn = predictor.Predict();
        double currentPrice = SymbolInfoDouble(Symbol(), SYMBOL_BID);
        double predictedPrice = currentPrice * (1 + predictedReturn);

        Print("Current: ", currentPrice, " Predicted: ", predictedPrice,
              " Change: ", DoubleToString(predictedReturn * 100, 2), "%");

        lastPrediction = TimeCurrent();
    }
}
```

### Signal Classification

```mql5
//+------------------------------------------------------------------+
//| ML Signal Classifier                                             |
//+------------------------------------------------------------------+
enum SIGNAL_TYPE {
    SIGNAL_NONE,
    SIGNAL_BUY,
    SIGNAL_SELL,
    SIGNAL_HOLD
};

class CMLSignalClassifier {
private:
    long m_onnxHandle;
    long m_session;

public:
    bool Init(string modelPath) {
        m_onnxHandle = OnnxCreate();
        m_session = OnnxCreateSession(m_onnxHandle, modelPath);

        return (m_session != INVALID_HANDLE);
    }

    SIGNAL_TYPE ClassifySignal() {
        // Extract features
        double features[10];

        // Price features
        double close[], rsi[], macd[];
        ArraySetAsSeries(close, true);
        CopyClose(Symbol(), Period(), 0, 20, close);

        // Calculate RSI
        int rsiHandle = iRSI(Symbol(), Period(), 14, PRICE_CLOSE);
        CopyBuffer(rsiHandle, 0, 0, 1, rsi);

        // Calculate MACD
        int macdHandle = iMACD(Symbol(), Period(), 12, 26, 9, PRICE_CLOSE);
        CopyBuffer(macdHandle, 0, 0, 1, macd);

        // Fill features
        features[0] = close[0];
        features[1] = close[1];
        features[2] = (close[0] - close[19]) / close[19];  // 20-period return
        features[3] = rsi[0] / 100.0;
        features[4] = macd[0];
        features[5] = Volume[0];
        features[6] = Volume[1];
        features[7] = (double)TimeHour(TimeCurrent()) / 24.0;
        features[8] = (double)TimeDayOfWeek(TimeCurrent()) / 7.0;
        features[9] = (double)Spread() / Point();

        // Normalize features (example)
        for(int i = 0; i < 10; i++) {
            features[i] = MathMax(-1, MathMin(1, features[i]));  // Clamp to [-1, 1]
        }

        // Prepare input
        float inputBuffer[10];
        for(int i = 0; i < 10; i++) {
            inputBuffer[i] = (float)features[i];
        }

        long inputShape[] = {1, 10};

        if(!OnnxSetInputFloat(m_session, 0, inputBuffer, inputShape)) return SIGNAL_NONE;
        if(!OnnxRun(m_session, 0)) return SIGNAL_NONE;

        // Get output (probabilities)
        long outputShape[];
        float probabilities[];

        if(!OnnxGetOutputFloat(m_session, 0, probabilities, outputShape)) return SIGNAL_NONE;

        // Find max probability
        int maxIndex = 0;
        float maxProb = probabilities[0];

        for(int i = 1; i < ArraySize(probabilities); i++) {
            if(probabilities[i] > maxProb) {
                maxProb = probabilities[i];
                maxIndex = i;
            }
        }

        // Return signal based on max probability index
        return (SIGNAL_TYPE)maxIndex;
    }

    void Release() {
        if(m_session != INVALID_HANDLE) OnnxReleaseSession(m_session);
        if(m_onnxHandle != INVALID_HANDLE) OnnxRelease(m_onnxHandle);
    }
};

// Usage in EA
CMLSignalClassifier *classifier;
#include <Trade/Trade.mqh>
CTrade trade;

int OnInit() {
    classifier = new CMLSignalClassifier();

    if(!classifier.Init("signal_classifier.onnx")) {
        delete classifier;
        return INIT_FAILED;
    }

    trade.SetExpertMagicNumber(12345);
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete classifier;
}

void OnTick() {
    static datetime lastSignal = 0;

    // Check for signal every minute
    if(TimeCurrent() - lastSignal > 60) {
        SIGNAL_TYPE signal = classifier.ClassifySignal();

        switch(signal) {
            case SIGNAL_BUY:
                if(!HasOpenPosition()) {
                    trade.Buy(0.1, Symbol());
                    Print("ML Buy Signal");
                }
                break;

            case SIGNAL_SELL:
                if(!HasOpenPosition()) {
                    trade.Sell(0.1, Symbol());
                    Print("ML Sell Signal");
                }
                break;

            case SIGNAL_HOLD:
                // Do nothing
                break;
        }

        lastSignal = TimeCurrent();
    }
}

bool HasOpenPosition() {
    for(int i = 0; i < PositionsTotal(); i++) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetInteger(POSITION_MAGIC) == 12345) {
                return true;
            }
        }
    }
    return false;
}
```

## Multiple Input Models

### Complex Feature Engineering

```mql5
//+------------------------------------------------------------------+
//| Multi-Input Model                                                 |
//+------------------------------------------------------------------+
bool RunMultiInputModel() {
    // Input 1: Price data (batch, sequence)
    double prices[];
    CopyClose(Symbol(), Period(), 0, 50, prices);

    float priceInput[];
    ArrayResize(priceInput, 50);
    for(int i = 0; i < 50; i++) {
        priceInput[i] = (float)prices[i];
    }
    long priceShape[] = {1, 50};

    // Input 2: Technical indicators (batch, features)
    float indicatorInput[5];
    indicatorInput[0] = (float)iRSI(Symbol(), Period(), 14, PRICE_CLOSE, 0, 0, 1)[0];
    indicatorInput[1] = (float)iCCI(Symbol(), Period(), 20, PRICE_CLOSE, 0, 0, 1)[0];
    indicatorInput[2] = (float)iATR(Symbol(), Period(), 14, 0, 0, 1)[0];
    indicatorInput[3] = (float)iBandsOnArray(Symbol(), Period(), 20, 0, 1, MODE_LOWER, 0)[0];
    indicatorInput[4] = (float)iBandsOnArray(Symbol(), Period(), 20, 0, 1, MODE_UPPER, 0)[0];
    long indicatorShape[] = {1, 5};

    // Set both inputs
    if(!OnnxSetInputFloat(onnxSession, 0, priceInput, priceShape)) return false;
    if(!OnnxSetInputFloat(onnxSession, 1, indicatorInput, indicatorShape)) return false;

    // Run inference
    if(!OnnxRun(onnxSession, 0)) return false;

    // Get output
    long outputShape[];
    float output[];

    if(!OnnxGetOutputFloat(onnxSession, 0, output, outputShape)) return false;

    Print("Prediction: ", output[0]);
    return true;
}
```

## GPU Acceleration

```mql5
//+------------------------------------------------------------------+
//| Initialize ONNX with GPU                                         |
//+------------------------------------------------------------------+
bool InitONNXWithGPU() {
    // Create runtime
    onnxHandle = OnnxCreate();

    // Check GPU availability
    int gpuCount = OnnxGetDeviceCount(onnxHandle, ONNX_DEVICE_TYPE_GPU);
    if(gpuCount == 0) {
        Print("No GPU available, using CPU");
        gpuCount = OnnxGetDeviceCount(onnxHandle, ONNX_DEVICE_TYPE_CPU);
    }

    // Create session with device
    int deviceIndex = 0;
    onnxSession = OnnxCreateSessionWithData(onnxHandle,
                                           "model.onnx",
                                           ONNX_DEVICE_TYPE_GPU,
                                           deviceIndex);

    if(onnxSession == INVALID_HANDLE) {
        // Fallback to CPU
        onnxSession = OnnxCreateSession(onnxHandle, "model.onnx");
    }

    return (onnxSession != INVALID_HANDLE);
}
```

## Performance Optimization

### Batch Prediction

```mql5
//+------------------------------------------------------------------+
//| Batch inference                                                  |
//+------------------------------------------------------------------+
void BatchPredict(double &features[], double &predictions[]) {
    int batchSize = ArraySize(predictions);
    int featureSize = ArraySize(features) / batchSize;

    // Prepare batch input
    float inputBuffer[];
    ArrayResize(inputBuffer, ArraySize(features));

    for(int i = 0; i < ArraySize(features); i++) {
        inputBuffer[i] = (float)features[i];
    }

    long inputShape[] = {batchSize, featureSize};

    // Set input and run
    if(!OnnxSetInputFloat(onnxSession, 0, inputBuffer, inputShape)) return;
    if(!OnnxRun(onnxSession, 0)) return;

    // Get batch output
    long outputShape[];
    float outputBuffer[];

    if(!OnnxGetOutputFloat(onnxSession, 0, outputBuffer, outputShape)) return;

    // Copy results
    for(int i = 0; i < batchSize; i++) {
        predictions[i] = (double)outputBuffer[i];
    }
}
```

## Error Handling

```mql5
//+------------------------------------------------------------------+
//| Safe ONNX inference with error handling                          |
//+------------------------------------------------------------------+
bool SafeInference(double &features[], double &result) {
    // Validate inputs
    if(ArraySize(features) == 0) {
        Print("Empty features array");
        return false;
    }

    // Check session
    if(onnxSession == INVALID_HANDLE) {
        Print("Invalid ONNX session");
        return false;
    }

    // Prepare input
    float inputBuffer[];
    ArrayResize(inputBuffer, ArraySize(features));
    for(int i = 0; i < ArraySize(features); i++) {
        inputBuffer[i] = (float)features[i];
    }

    long inputShape[] = {1, ArraySize(features)};

    // Set input with error check
    if(!OnnxSetInputFloat(onnxSession, 0, inputBuffer, inputShape)) {
        Print("Failed to set input: ", GetLastError());
        return false;
    }

    // Run inference with error check
    if(!OnnxRun(onnxSession, 0)) {
        Print("Inference failed: ", GetLastError());
        return false;
    }

    // Get output with error check
    long outputShape[];
    float outputBuffer[];

    if(!OnnxGetOutputFloat(onnxSession, 0, outputBuffer, outputShape)) {
        Print("Failed to get output: ", GetLastError());
        return false;
    }

    // Validate output
    if(ArraySize(outputBuffer) == 0) {
        Print("Empty output buffer");
        return false;
    }

    // Check for NaN/Inf
    if(outputBuffer[0] != outputBuffer[0]) {  // NaN check
        Print("Invalid output: NaN");
        return false;
    }

    result = (double)outputBuffer[0];
    return true;
}
```

## Complete Trading Example

```mql5
//+------------------------------------------------------------------+
//| ML-Based Trading EA                                              |
//+------------------------------------------------------------------+
#property strict

#include <Trade/Trade.mqh>

// Input parameters
input string ModelPath = "trading_model.onnx";
input double ConfidenceThreshold = 0.7;
input double LotSize = 0.1;
input int MagicNumber = 54321;

// Global objects
long onnxHandle;
long onnxSession;
CTrade trade;

//+------------------------------------------------------------------+
//| Initialize                                                       |
//+------------------------------------------------------------------+
int OnInit() {
    // Create ONNX runtime
    onnxHandle = OnnxCreate();
    if(onnxHandle == INVALID_HANDLE) {
        Print("Failed to create ONNX runtime");
        return INIT_FAILED;
    }

    // Create session
    onnxSession = OnnxCreateSession(onnxHandle, ModelPath);
    if(onnxSession == INVALID_HANDLE) {
        Print("Failed to load model: ", ModelPath);
        OnnxRelease(onnxHandle);
        return INIT_FAILED;
    }

    // Configure trade
    trade.SetExpertMagicNumber(MagicNumber);
    trade.SetDeviationInPoints(10);

    Print("ML Trading EA initialized successfully");
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Deinitialize                                                     |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
    if(onnxSession != INVALID_HANDLE) {
        OnnxReleaseSession(onnxSession);
    }
    if(onnxHandle != INVALID_HANDLE) {
        OnnxRelease(onnxHandle);
    }
}

//+------------------------------------------------------------------+
//| Extract features for prediction                                  |
//+------------------------------------------------------------------+
void ExtractFeatures(double &features[]) {
    ArrayResize(features, 15);

    // Price data (normalized)
    double close[];
    ArraySetAsSeries(close, true);
    CopyClose(Symbol(), Period(), 0, 10, close);

    double basePrice = close[9];
    for(int i = 0; i < 10; i++) {
        features[i] = (close[i] - basePrice) / basePrice;
    }

    // Technical indicators
    features[10] = iRSI(Symbol(), Period(), 14, PRICE_CLOSE, 0, 0, 1)[0] / 100.0;
    features[11] = iCCI(Symbol(), Period(), 20, PRICE_CLOSE, 0, 0, 1)[0] / 100.0;
    features[12] = iATR(Symbol(), Period(), 14, 0) / Point();
    features[13] = iMACD(Symbol(), Period(), 12, 26, 9, PRICE_CLOSE, MODE_MAIN, 0, 0, 1)[0];
    features[14] = (double)TimeHour(TimeCurrent()) / 24.0;
}

//+------------------------------------------------------------------+
//| Get ML prediction                                                |
//+------------------------------------------------------------------+
bool GetPrediction(double &signal, double &confidence) {
    // Extract features
    double features[];
    ExtractFeatures(features);

    // Prepare input
    float inputBuffer[];
    ArrayResize(inputBuffer, ArraySize(features));

    for(int i = 0; i < ArraySize(features); i++) {
        inputBuffer[i] = (float)features[i];
    }

    long inputShape[] = {1, ArraySize(features)};

    // Run inference
    if(!OnnxSetInputFloat(onnxSession, 0, inputBuffer, inputShape)) return false;
    if(!OnnxRun(onnxSession, 0)) return false;

    // Get output (signal and confidence)
    long outputShape[];
    float output[];

    if(!OnnxGetOutputFloat(onnxSession, 0, output, outputShape)) return false;

    signal = output[0];       // -1 = sell, 0 = hold, 1 = buy
    confidence = output[1];   // 0-1 confidence score

    return true;
}

//+------------------------------------------------------------------+
//| Main tick function                                               |
//+------------------------------------------------------------------+
void OnTick() {
    static datetime lastTrade = 0;

    // Only trade on new bar
    static datetime lastBar = 0;
    datetime currentBar = iTime(Symbol(), Period(), 0);
    if(currentBar == lastBar) return;
    lastBar = currentBar;

    // Get prediction
    double signal, confidence;
    if(!GetPrediction(signal, confidence)) return;

    Print("Signal: ", signal, " Confidence: ", confidence);

    // Check if confidence meets threshold
    if(confidence < ConfidenceThreshold) {
        Print("Confidence too low: ", confidence);
        return;
    }

    // Execute trade if no position exists
    if(!HasOpenPosition()) {
        if(signal > 0.5) {
            // Buy signal
            if(trade.Buy(LotSize, Symbol())) {
                Print("ML Buy executed");
            }
        }
        else if(signal < -0.5) {
            // Sell signal
            if(trade.Sell(LotSize, Symbol())) {
                Print("ML Sell executed");
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Check for open positions                                         |
//+------------------------------------------------------------------+
bool HasOpenPosition() {
    for(int i = 0; i < PositionsTotal(); i++) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetInteger(POSITION_MAGIC) == MagicNumber &&
               PositionGetString(POSITION_SYMBOL) == Symbol()) {
                return true;
            }
        }
    }
    return false;
}
```

## Best Practices

1. **Model versioning** - Keep track of model versions
2. **Feature normalization** - Match training preprocessing
3. **Error handling** - Always check return values
4. **Performance monitoring** - Log inference time
5. **Confidence thresholds** - Don't trade on low confidence
6. **Model retraining** - Plan for periodic model updates
7. **Fallback logic** - Handle ONNX failures gracefully

## Troubleshooting

**Model not loading:**
- Check file path is correct
- Verify ONNX format compatibility
- Check MQL5 build version (needs 2615+)

**Poor predictions:**
- Verify feature preprocessing matches training
- Check input/output tensor shapes
- Validate model on test data first

**Performance issues:**
- Reduce model complexity
- Use batch inference when possible
- Consider GPU acceleration

## See Also

- [OpenCL](working_with_opencl.md) - GPU computing
- [Mathematics](mathematics.md) - Mathematical functions
- [Expert Advisor](expert.md) - EA development
