# Generic Programming in MQL5

MQL5 supports generic programming through templates, enabling type-safe and reusable code components. Templates work with classes, functions, and structures.

## Overview

Generic programming allows you to write code that works with multiple data types while maintaining type safety. MQL5 templates are similar to C++ templates.

## Template Functions

### Basic Template Function

```mql5
// Generic function to find maximum value
template<typename T>
T Max(T a, T b) {
    return (a > b) ? a : b;
}

// Usage
void OnStart() {
    int intMax = Max(10, 20);           // T = int
    double doubleMax = Max(1.5, 2.3);   // T = double
    Print("Int max: ", intMax);
    Print("Double max: ", doubleMax);
}
```

### Multiple Template Parameters

```mql5
template<typename T1, typename T2>
bool AreEqual(T1 a, T2 b) {
    return (a == (T1)b);
}

// Usage
void OnStart() {
    bool result1 = AreEqual(10, 10.0);    // Compare int with double
    bool result2 = AreEqual(1.5, 2);      // Compare double with int
}
```

### Template Functions with Arrays

```mql5
// Generic function to find array sum
template<typename T>
T ArraySum(T &arr[], int size) {
    T sum = 0;
    for(int i = 0; i < size; i++) {
        sum += arr[i];
    }
    return sum;
}

// Generic function to sort array
template<typename T>
void SortArray(T &arr[], int size) {
    for(int i = 0; i < size - 1; i++) {
        for(int j = 0; j < size - i - 1; j++) {
            if(arr[j] > arr[j + 1]) {
                T temp = arr[j];
                arr[j] = arr[j + 1];
                arr[j + 1] = temp;
            }
        }
    }
}

// Usage
void OnStart() {
    int intArray[] = {5, 2, 8, 1, 9};
    double doubleArray[] = {1.5, 3.2, 0.8, 2.1};

    int intSum = ArraySum(intArray, 5);
    double doubleSum = ArraySum(doubleArray, 4);

    Print("Int sum: ", intSum);
    Print("Double sum: ", doubleSum);

    SortArray(intArray, 5);
    SortArray(doubleArray, 4);
}
```

## Template Classes

### Basic Template Class

```mql5
// Generic stack implementation
template<typename T>
class CStack {
private:
    T m_array[];
    int m_size;
    int m_capacity;

public:
    CStack() : m_size(0), m_capacity(10) {
        ArrayResize(m_array, m_capacity);
    }

    void Push(T value) {
        if(m_size >= m_capacity) {
            m_capacity *= 2;
            ArrayResize(m_array, m_capacity);
        }
        m_array[m_size++] = value;
    }

    T Pop() {
        if(m_size <= 0) {
            Print("Stack is empty!");
            return (T)0;
        }
        return m_array[--m_size];
    }

    int Size() { return m_size; }
    bool IsEmpty() { return m_size == 0; }
};

// Usage
void OnStart() {
    CStack<int> intStack;
    intStack.Push(10);
    intStack.Push(20);
    intStack.Push(30);

    Print("Stack size: ", intStack.Size());
    while(!intStack.IsEmpty()) {
        Print("Popped: ", intStack.Pop());
    }

    CStack<double> doubleStack;
    doubleStack.Push(1.5);
    doubleStack.Push(2.3);
}
```

### Template Class with Multiple Types

```mql5
// Generic key-value pair
template<typename TKey, typename TValue>
class CKeyValuePair {
private:
    TKey m_key;
    TValue m_value;

public:
    CKeyValuePair(TKey key, TValue value) : m_key(key), m_value(value) {}

    TKey GetKey() { return m_key; }
    TValue GetValue() { return m_value; }
    void SetValue(TValue value) { m_value = value; }
};

// Usage
void OnStart() {
    CKeyValuePair<string, int> pair1("Age", 25);
    CKeyValuePair<int, double> pair2(100, 3.14);

    Print(pair1.GetKey(), " = ", pair1.GetValue());
    Print(pair2.GetKey(), " = ", pair2.GetValue());
}
```

## Template Specialization

MQL5 doesn't support explicit template specialization like C++, but you can achieve similar results through function overloading:

```mql5
// Generic function
template<typename T>
void Process(T value) {
    Print("Generic processing: ", value);
}

// Overload for specific type
void Process(string value) {
    Print("String processing: ", value);
}

// Usage
void OnStart() {
    Process(10);        // Uses template
    Process("Hello");   // Uses overloaded function
}
```

## Common Template Patterns

### Smart Pointer

```mql5
// Auto-pointer template
template<typename T>
class CAutoPtr {
private:
    T* m_ptr;

public:
    CAutoPtr(T* ptr = NULL) : m_ptr(ptr) {}

    ~CAutoPtr() {
        delete m_ptr;
    }

    T* operator->() { return m_ptr; }
    T& operator*() { return *m_ptr; }

    void Reset(T* ptr = NULL) {
        delete m_ptr;
        m_ptr = ptr;
    }

    T* Get() { return m_ptr; }
};

// Usage
void OnStart() {
    CAutoPtr<int> intPtr(new int(42));
    Print("Value: ", *intPtr);

    CAutoPtr<string> strPtr(new string("Hello"));
    Print("String: ", *strPtr);
}
```

### Generic Container

```mql5
// Simple generic vector
template<typename T>
class CVector {
private:
    T m_data[];
    int m_size;

public:
    CVector() : m_size(0) {}

    void Add(T value) {
        int newSize = m_size + 1;
        ArrayResize(m_data, newSize);
        m_data[m_size] = value;
        m_size = newSize;
    }

    T Get(int index) {
        if(index >= 0 && index < m_size) {
            return m_data[index];
        }
        Print("Index out of bounds!");
        return (T)0;
    }

    void Set(int index, T value) {
        if(index >= 0 && index < m_size) {
            m_data[index] = value;
        }
    }

    int Size() { return m_size; }

    void Clear() {
        ArrayFree(m_data);
        m_size = 0;
    }
};
```

### Generic Comparator

```mql5
// Generic comparator
template<typename T>
class CComparator {
public:
    static bool LessThan(T a, T b) { return a < b; }
    static bool GreaterThan(T a, T b) { return a > b; }
    static bool Equal(T a, T b) { return a == b; }
};

// Specialization for pointers
template<typename T>
class CComparator<T*> {
public:
    static bool LessThan(T* a, T* b) { return *a < *b; }
    static bool GreaterThan(T* a, T* b) { return *a > *b; }
    static bool Equal(T* a, T* b) { return *a == *b; }
};

// Usage
void OnStart() {
    int a = 10, b = 20;

    bool result1 = CComparator<int>::LessThan(a, b);
    bool result2 = CComparator<int*>::LessThan(&a, &b);

    Print("10 < 20: ", result1);
    Print("&10 < &20: ", result2);
}
```

## Templates with Standard Library

```mql5
#include <Arrays/ArrayObj.mqh>

// Generic object container
template<typename T>
class CObjectContainer {
private:
    CArrayObj m_objects;

public:
    void Add(T* obj) {
        m_objects.Add(obj);
    }

    T* At(int index) {
        return (T*)m_objects.At(index);
    }

    int Total() {
        return m_objects.Total();
    }

    void Clear() {
        for(int i = m_objects.Total() - 1; i >= 0; i--) {
            delete m_objects.At(i);
        }
        m_objects.Clear();
    }
};

// Usage example
class CData : public CObject {
public:
    int value;
    CData(int v) : value(v) {}
};

void OnStart() {
    CObjectContainer<CData> container;
    container.Add(new CData(10));
    container.Add(new CData(20));
    container.Add(new CData(30));

    for(int i = 0; i < container.Total(); i++) {
        CData* data = container.At(i);
        Print("Value: ", data.value);
    }

    container.Clear();
}
```

## Type Traits (Manual)

Since MQL5 doesn't have built-in type traits, you can implement them manually:

```mql5
// Simple type checker
template<typename T>
class CTypeTraits {
public:
    static bool IsInteger() { return false; }
    static bool IsFloat() { return false; }
};

// Specialization for int
template<>
class CTypeTraits<int> {
public:
    static bool IsInteger() { return true; }
    static bool IsFloat() { return false; }
};

// Specialization for double
template<>
class CTypeTraits<double> {
public:
    static bool IsInteger() { return false; }
    static bool IsFloat() { return true; }
};
```

## Best Practices

1. **Use meaningful type names**: `T` is fine, but `TKey`, `TValue` are more descriptive
2. **Document template requirements**: Specify what operations template type must support
3. **Keep it simple**: Complex template hierarchies can be hard to debug
4. **Test with multiple types**: Ensure your templates work with different data types
5. **Consider performance**: Templates can increase code size

## Limitations

- No explicit template specialization
- No variadic templates
- No template template parameters
- Limited type inference (must specify template arguments explicitly in most cases)

## See Also

- [OOP](oop.md) - Object-oriented programming
- [Data Structures](datastructures.md) - Container classes
- [Standard Library](https://www.mql5.com/en/docs/standard_library) - Built-in generic containers
