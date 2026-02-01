---
title: Object-Oriented Programming in MQL5
description: Complete guide to OOP concepts including classes, structures, inheritance, polymorphism, virtual functions, and best practices
source: https://www.mql5.com/en/docs/basis/types/classes
fetched: 2025-02-01
category: Language
---

# Object-Oriented Programming in MQL5

## Table of Contents

1. [Introduction](#introduction)
2. [Structures](#structures)
3. [Classes](#classes)
4. [Access Specifiers](#access-specifiers)
5. [Constructors and Destructors](#constructors-and-destructors)
6. [Class Methods](#class-methods)
7. [Inheritance](#inheritance)
8. [Polymorphism](#polymorphism)
9. [Virtual Functions](#virtual-functions)
10. [Abstract Classes](#abstract-classes)
11. [Interfaces](#interfaces)
12. [Operator Overloading](#operator-overloading)
13. [Static Members](#static-members)
14. [Function Templates](#function-templates)
15. [Class Templates](#class-templates)
16. [Memory Management](#memory-management)
17. [Best Practices](#best-practices)
18. [See Also](#see-also)

---

## Introduction

Object-oriented programming (OOP) is programming primarily focused on data, while data and behavior are being inseparably linked. Data and behavior together constitute a **class**, while **objects** are class instances.

### Key OOP Components

- **Encapsulation**: Combining data and behavior, hiding implementation details
- **Inheritance**: Creating new types from existing ones
- **Polymorphism**: Different behaviors for the same interface
- **Abstraction**: Modeling real-world concepts

---

## Structures

A **structure** is a set of elements of any type (except `void`). Structures combine logically related data of different types.

### Structure Declaration

```mql5
struct structure_name
{
    elements_description
};
```

### Simple Structures

Structures without strings, class objects, pointers, or dynamic arrays are called **simple structures**. They can be:
- Passed as parameters to imported DLL functions
- Copied only between objects of the same type or inheritance lineage

**Example: Trade Settings Structure**

```mql5
struct TradeSettings
{
    double take;        // Take profit price
    double stop;        // Stop loss price
    uchar  slippage;    // Acceptable slippage (0-255)
};

// Initialize with values
TradeSettings my_settings = {0.0, 0.0, 5};

// Access members
my_settings.take = 1.2500;
my_settings.stop = 1.2450;
```

### Structure Alignment (pack)

The `pack` attribute controls field alignment in memory:

```mql5
// Default: pack(1) - no padding, fields follow each other
struct SimpleStruct pack()
{
    char   c;  // 1 byte
    short  s;  // 2 bytes
    int    i;  // 4 bytes
    double d;  // 8 bytes
}; // Total size: 15 bytes

// With 4-byte alignment
struct AlignedStruct pack(4)
{
    char   c;  // 1 byte + 3 bytes padding
    short  s;  // 2 bytes + 2 bytes padding
    int    i;  // 4 bytes
    double d;  // 8 bytes
}; // Total size: 16 bytes

// Get member offset
Print("offset of d: ", offsetof(AlignedStruct, d));
```

**Best Practice**: Order members by size (largest first) to minimize padding:

```mql5
struct OptimalStruct pack(4)
{
    double d;  // 8 bytes - aligned
    int    i;  // 4 bytes - aligned
    short  s;  // 2 bytes - aligned
    char   c;  // 1 byte + 1 byte padding
}; // Total size: 16 bytes (minimal waste)
```

### Final Specifier

Prevent inheritance from a structure:

```mql5
struct Settings final
{
    int    max_orders;
    double lot_size;
};

// Compiler error: cannot inherit from 'Settings'
// struct TradeSettings : Settings { };
```

### Structure Copying Rules

```mql5
struct Animal
{
    int  legs;
    bool tail;
};

struct Dog : Animal
{
    bool hunting;
};

struct Cat : Animal
{
    bool home;
};

void OnStart()
{
    Dog dog;
    Cat cat;
    Animal animal;

    // Allowed: same type or lineage
    dog = animal;  // OK: Animal -> Dog
    animal = dog;  // OK: Dog -> Animal

    // Error: unrelated structures in lineage
    // cat = dog;   // Compiler error!
}
```

---

## Classes

**Classes** differ from structures in key ways:

| Feature | Class | Structure |
|---------|-------|-----------|
| Keyword | `class` | `struct` |
| Default access | `private` | `public` |
| Virtual functions | Yes | No |
| `new` operator | Yes | No |
| Inheritance | From classes only | From structures only |

### Basic Class Declaration

```mql5
class CMyClass
{
private:
    int    m_value;      // Member variable (m_ prefix)

public:
    // Constructor
    CMyClass() { m_value = 0; }

    // Destructor
    ~CMyClass() { Print("Object destroyed"); }

    // Method
    void SetValue(int v) { m_value = v; }
    int  GetValue()      { return m_value; }
};
```

---

## Access Specifiers

Control visibility of class members:

- **`public`**: Accessible from anywhere
- **`protected`**: Accessible within class and derived classes
- **`private`**: Accessible only within the class

```mql5
class CAccount
{
private:
    double m_balance;        // Hidden internal state

protected:
    bool   VerifyAmount(double amount);  // Internal use

public:
    bool   Deposit(double amount);
    bool   Withdraw(double amount);
    double GetBalance();      // Read-only access
};
```

**Best Practices**:
- Make data members `private`
- Provide public getter/setter methods
- Use `protected` for methods needed by derived classes

### Delete Specifier

Prevent use of specific functions:

```mql5
class CSecureClass
{
public:
    void SetValue(double v) { m_value = v; }

    // Disable int overload
    void SetValue(int) = delete;

    // Disable copy assignment
    void operator=(const CSecureClass&) = delete;

private:
    double m_value;
};

void OnStart()
{
    CSecureClass obj;
    obj.SetValue(3.14);   // OK
    // obj.SetValue(3);     // Error: deleted function
}
```

---

## Constructors and Destructors

### Constructors

Special functions called when objects are created:

```mql5
class CPerson
{
private:
    string m_first_name;
    string m_last_name;

public:
    // Default constructor
    CPerson() { Print("Default constructor"); }

    // Parametric constructor
    CPerson(string first, string last)
    {
        m_first_name = first;
        m_last_name = last;
    }

    // Constructor with initialization list
    CPerson(string full_name) : m_first_name(""), m_last_name("")
    {
        // Parse full_name into first/last
        int pos = StringFind(full_name, " ");
        if(pos > 0)
        {
            m_first_name = StringSubstr(full_name, 0, pos);
            m_last_name = StringSubstr(full_name, pos + 1);
        }
    }
};
```

**Constructor Types**:
- **Default**: No parameters
- **Parametric**: With parameters
- **Copy**: Takes reference to same type
- **Initialization list**: Efficient member initialization

### Constructor with Initialization List

```mql5
class CFastInit
{
private:
    int    m_id;
    double m_value;

public:
    // Efficient: initializes members directly
    CFastInit(int id, double val) : m_id(id), m_value(val)
    {
        // Members already initialized
    }

    // Less efficient: default init then assign
    CFastInit(int id, double val)
    {
        m_id = id;        // Assignment, not initialization
        m_value = val;
    }
};
```

### Destructor

Called when object is destroyed:

```mql5
class CResourceManager
{
private:
    int m_handle;

public:
    CResourceManager() { m_handle = FileOpen("data.bin", FILE_READ); }

    ~CResourceManager()
    {
        if(m_handle != INVALID_HANDLE)
            FileClose(m_handle);
        Print("Resource cleaned up");
    }
};
```

**Key Points**:
- Destructors are always virtual in MQL5
- Called automatically for stack objects
- Must call `delete` for dynamic objects

---

## Class Methods

### Defining Methods

**Inside class** (inline):

```mql5
class CPoint
{
private:
    int m_x, m_y;

public:
    int GetX() { return m_x; }  // Inline method
    int GetY() { return m_y; }
};
```

**Outside class**:

```mql5
class CPoint
{
private:
    int m_x, m_y;

public:
    int GetX();
    int GetY();
};

// Method definition outside class
int CPoint::GetX()
{
    return m_x;
}

int CPoint::GetY()
{
    return m_y;
}
```

### Const Methods

Methods that don't modify the object:

```mql5
class CReadOnlyData
{
private:
    double m_value;

public:
    // Const method - promises not to modify object
    double GetValue() const { return m_value; }

    // Non-const method - can modify object
    void SetValue(double v) { m_value = v; }
};
```

### This Pointer

Reference to the current object:

```mql5
class CNumber
{
private:
    int m_value;

public:
    CNumber& SetValue(int v)
    {
        m_value = v;
        return this;  // Return reference for chaining
    }
};

void OnStart()
{
    CNumber num;
    num.SetValue(10).SetValue(20);  // Method chaining
}
```

---

## Inheritance

Creating new classes from existing ones:

```mql5
// Base class
class CAnimal
{
protected:
    string m_name;

public:
    CAnimal(string name) : m_name(name) {}
    virtual void Sound() { Print("Unknown sound"); }
};

// Derived class
class CDog : public CAnimal
{
public:
    CDog(string name) : CAnimal(name) {}

    // Override base method
    void Sound() override
    {
        Print(m_name + " says: Woof!");
    }
};

// Another derived class
class CCat : public CAnimal
{
public:
    CCat(string name) : CAnimal(name) {}

    void Sound() override
    {
        Print(m_name + " says: Meow!");
    }
};
```

### Inheritance Access

```mql5
class Base
{
public:
    int    public_var;
protected:
    int    protected_var;
private:
    int    private_var;
};

// public inheritance
class PublicDerived : public Base
{
    // public_var -> public
    // protected_var -> protected
    // private_var -> inaccessible
};

// protected inheritance
class ProtectedDerived : protected Base
{
    // public_var -> protected
    // protected_var -> protected
    // private_var -> inaccessible
};

// private inheritance
class PrivateDerived : private Base
{
    // public_var -> private
    // protected_var -> private
    // private_var -> inaccessible
};
```

### Calling Base Class Constructors

```mql5
class Base
{
public:
    Base(int x) { Print("Base constructor: ", x); }
};

class Derived : public Base
{
public:
    Derived() : Base(42)  // Must call base constructor
    {
        Print("Derived constructor");
    }
};
```

---

## Polymorphism

Different behaviors through the same interface:

```mql5
class CShape
{
public:
    virtual double GetArea() = 0;  // Pure virtual
};

class CCircle : public CShape
{
private:
    double m_radius;

public:
    CCircle(double r) : m_radius(r) {}

    double GetArea() override
    {
        return M_PI * m_radius * m_radius;
    }
};

class CRectangle : public CShape
{
private:
    double m_width, m_height;

public:
    CRectangle(double w, double h) : m_width(w), m_height(h) {}

    double GetArea() override
    {
        return m_width * m_height;
    }
};

void OnStart()
{
    CShape* shapes[2];
    shapes[0] = new CCircle(5.0);
    shapes[1] = new CRectangle(3.0, 4.0);

    // Polymorphic calls
    for(int i = 0; i < 2; i++)
    {
        Print("Area: ", shapes[i].GetArea());
    }

    // Cleanup
    for(int i = 0; i < 2; i++)
        delete shapes[i];
}
```

---

## Virtual Functions

Enable runtime method dispatch:

```mql5
class CBase
{
public:
    // Virtual function - can be overridden
    virtual void Execute()
    {
        Print("Base execution");
    }

    // Pure virtual - must be overridden
    virtual void Initialize() = 0;
};

class CDerived : public CBase
{
public:
    // Override virtual function
    void Execute() override
    {
        Print("Derived execution");
    }

    // Must implement pure virtual
    void Initialize() override
    {
        Print("Derived initialized");
    }
};
```

**Virtual vs Non-Virtual**:

```mql5
class CBase
{
public:
    virtual void    VirtualMethod()   { Print("Base virtual"); }
    void            NonVirtualMethod() { Print("Base non-virtual"); }
};

class CDerived : public CBase
{
public:
    void    VirtualMethod()   override { Print("Derived virtual"); }
    void    NonVirtualMethod()         { Print("Derived non-virtual"); }
};

void OnStart()
{
    CDerived derived;
    CBase*   base_ptr = &derived;

    derived.VirtualMethod();      // "Derived virtual"
    derived.NonVirtualMethod();   // "Derived non-virtual"

    base_ptr.VirtualMethod();     // "Derived virtual" (polymorphic)
    base_ptr.NonVirtualMethod();  // "Base non-virtual" (static binding)
}
```

---

## Abstract Classes

Classes with at least one pure virtual function:

```mql5
// Abstract class - cannot be instantiated
class CInstrument
{
protected:
    string m_symbol;

public:
    CInstrument(string symbol) : m_symbol(symbol) {}

    // Pure virtual function
    virtual double GetPrice() = 0;
    virtual void    Update() = 0;

    // Regular method with implementation
    string GetSymbol() { return m_symbol; }
};

// Concrete class - implements all pure virtual functions
class CForexInstrument : public CInstrument
{
private:
    double m_bid, m_ask;

public:
    CForexInstrument(string symbol) : CInstrument(symbol)
    {
        m_bid = 0;
        m_ask = 0;
    }

    double GetPrice() override
    {
        return (m_bid + m_ask) / 2.0;
    }

    void Update() override
    {
        // Update prices from market
        SymbolInfoTick(m_symbol, m_last_tick);
        m_bid = m_last_tick.bid;
        m_ask = m_last_tick.ask;
    }

private:
    MqlTick m_last_tick;
};

void OnStart()
{
    // CInstrument instrument;  // Error: cannot instantiate abstract class

    CForexInstrument eurusd("EURUSD");
    eurusd.Update();
    Print("EURUSD Price: ", eurusd.GetPrice());
}
```

---

## Interfaces

Pure abstract classes with no data members:

```mql5
// Interface defines contract
interface ITradable
{
    bool CanTrade();           // Check if trading allowed
    bool OpenPosition();       // Open position
    bool ClosePosition();      // Close position
};

// Multiple interface implementation
class CExpertAdvisor : public ITradable
{
private:
    bool m_is_active;

public:
    CExpertAdvisor() { m_is_active = true; }

    // Implement interface methods
    bool CanTrade() override
    {
        return m_is_active && TerminalInfoInteger(TERMINAL_TRADE_ALLOWED);
    }

    bool OpenPosition() override
    {
        if(!CanTrade())
            return false;

        // Trading logic here
        Print("Position opened");
        return true;
    }

    bool ClosePosition() override
    {
        // Close logic here
        Print("Position closed");
        return true;
    }
};

void OnStart()
{
    ITradable* bot = new CExpertAdvisor();

    if(bot.CanTrade())
        bot.OpenPosition();

    delete bot;
}
```

**Interface Rules**:
- Cannot have data members
- Cannot have constructors/destructors
- All methods are implicitly `public` and `virtual`
- Can inherit from other interfaces
- Classes can implement multiple interfaces

---

## Operator Overloading

Define custom behavior for operators:

```mql5
class CComplex
{
private:
    double m_real;
    double m_imag;

public:
    CComplex(double r = 0, double i = 0) : m_real(r), m_imag(i) {}

    // Addition operator
    CComplex operator+(const CComplex& other) const
    {
        return CComplex(m_real + other.m_real, m_imag + other.m_imag);
    }

    // Equality operator
    bool operator==(const CComplex& other) const
    {
        return (m_real == other.m_real) && (m_imag == other.m_imag);
    }

    // Assignment operator
    CComplex& operator=(const CComplex& other)
    {
        if(this != &other)  // Self-assignment check
        {
            m_real = other.m_real;
            m_imag = other.m_imag;
        }
        return this;
    }

    // Index operator for arrays
    double& operator[](int index)
    {
        if(index == 0)
            return m_real;
        else
            return m_imag;
    }

    string ToString() const
    {
        return StringFormat("%.2f + %.2fi", m_real, m_imag);
    }
};

void OnStart()
{
    CComplex c1(3, 4);
    CComplex c2(1, 2);

    CComplex c3 = c1 + c2;  // Uses operator+
    Print("c3 = ", c3.ToString());  // "4.00 + 6.00i"

    if(c1 == c2)
        Print("Equal");
    else
        Print("Not equal");

    c3[0] = 10;  // Set real part
}
```

---

## Static Members

Shared among all instances:

```mql5
class CCounter
{
private:
    static int s_count;      // Static member - one copy for all objects
    int       m_id;          // Instance member - unique per object

public:
    CCounter()
    {
        s_count++;           // Increment shared counter
        m_id = s_count;      // Assign unique ID
    }

    ~CCounter()
    {
        s_count--;           // Decrement shared counter
    }

    int GetID() const { return m_id; }

    // Static method - can access only static members
    static int GetCount()
    {
        return s_count;
    }
};

// Initialize static member outside class
int CCounter::s_count = 0;

void OnStart()
{
    Print("Initial count: ", CCounter.GetCount());  // 0

    CCounter* c1 = new CCounter();
    CCounter* c2 = new CCounter();

    Print("c1 ID: ", c1.GetID());        // 1
    Print("c2 ID: ", c2.GetID());        // 2
    Print("Count: ", CCounter.GetCount()); // 2

    delete c1;
    Print("After delete c1: ", CCounter.GetCount()); // 1

    delete c2;
    Print("After delete c2: ", CCounter.GetCount()); // 0
}
```

**Static Use Cases**:
- Counting instances
- Shared configuration
- Factory methods
- Utility functions

---

## Function Templates

Generic functions working with multiple types:

```mql5
// Template function to find maximum
template<typename T>
T Max(T a, T b)
{
    return (a > b) ? a : b;
}

// Template function for array sorting
template<typename T>
void SortArray(T& arr[], int count = 0)
{
    if(count == 0)
        count = ArraySize(arr);

    for(int i = 0; i < count - 1; i++)
    {
        for(int j = i + 1; j < count; j++)
        {
            if(arr[i] > arr[j])
            {
                T temp = arr[i];
                arr[i] = arr[j];
                arr[j] = temp;
            }
        }
    }
}

void OnStart()
{
    // Works with int
    int i1 = 10, i2 = 20;
    Print("Max int: ", Max(i1, i2));  // 20

    // Works with double
    double d1 = 3.14, d2 = 2.71;
    Print("Max double: ", Max(d1, d2));  // 3.14

    // Works with arrays
    int int_arr[] = {5, 2, 8, 1, 9};
    SortArray(int_arr);
    Print("Sorted: ", int_arr[0], ", ", int_arr[1]);
}
```

---

## Class Templates

Generic classes:

```mql5
// Template class for a simple container
template<typename T>
class CContainer
{
private:
    T     m_items[];
    int   m_size;

public:
    CContainer() { m_size = 0; }

    void Add(T item)
    {
        ArrayResize(m_items, m_size + 1);
        m_items[m_size] = item;
        m_size++;
    }

    T Get(int index)
    {
        if(index >= 0 && index < m_size)
            return m_items[index];
        return (T)0;  // Default value
    }

    int GetSize() { return m_size; }
};

void OnStart()
{
    // Container of integers
    CContainer<int> int_container;
    int_container.Add(10);
    int_container.Add(20);
    Print("Int container size: ", int_container.GetSize());  // 2
    Print("Value at 0: ", int_container.Get(0));  // 10

    // Container of doubles
    CContainer<double> dbl_container;
    dbl_container.Add(1.5);
    dbl_container.Add(2.5);
    Print("Double container size: ", dbl_container.GetSize());  // 2
    Print("Value at 1: ", dbl_container.Get(1));  // 2.5
}
```

---

## Memory Management

### Stack vs Heap

```mql5
class CMyClass
{
public:
    int value;

    CMyClass() { value = 0; Print("Constructor"); }
    ~CMyClass() { Print("Destructor"); }
};

void OnStart()
{
    // Stack allocation - automatic cleanup
    CMyClass stack_obj;
    stack_obj.value = 10;
    // Destructor called automatically when function exits

    // Heap allocation - manual cleanup required
    CMyClass* heap_obj = new CMyClass();
    heap_obj.value = 20;

    // Must delete manually
    delete heap_obj;
}
```

### Dynamic Arrays of Objects

```mql5
class CPoint
{
public:
    int x, y;

    CPoint() { x = 0; y = 0; }
};

void OnStart()
{
    // Static array of objects
    CPoint points[5];  // Requires default constructor

    // Dynamic array of objects
    CPoint* dynamic_points[];
    ArrayResize(dynamic_points, 10);

    for(int i = 0; i < 10; i++)
    {
        dynamic_points[i] = new CPoint();
        dynamic_points[i].x = i;
        dynamic_points[i].y = i * 2;
    }

    // Must free memory
    for(int i = 0; i < 10; i++)
        delete dynamic_points[i];

    ArrayFree(dynamic_points);
}
```

### Pointers and References

```mql5
class CNode
{
public:
    int    value;
    CNode* next;

    CNode(int v) : value(v), next(NULL) {}
};

void OnStart()
{
    // Create linked list
    CNode* head = new CNode(1);
    head.next = new CNode(2);
    head.next.next = new CNode(3);

    // Traverse and print
    CNode* current = head;
    while(current != NULL)
    {
        Print("Value: ", current.value);
        current = current.next;
    }

    // Cleanup
    current = head;
    while(current != NULL)
    {
        CNode* temp = current;
        current = current.next;
        delete temp;
    }
}
```

---

## Design Patterns

### Singleton Pattern

Ensure only one instance of a class exists:

```mql5
class CTradeManager
{
private:
    static CTradeManager* s_instance;
    bool m_is_active;

    // Private constructor
    CTradeManager() { m_is_active = false; }

public:
    // Delete copy operations
    CTradeManager(const CTradeManager&) = delete;
    void operator=(const CTradeManager&) = delete;

    // Get singleton instance
    static CTradeManager* GetInstance()
    {
        if(s_instance == NULL)
            s_instance = new CTradeManager();
        return s_instance;
    }

    void Activate() { m_is_active = true; }
    bool IsActive() { return m_is_active; }
};

// Initialize static member
CTradeManager* CTradeManager::s_instance = NULL;

void OnStart()
{
    CTradeManager* tm1 = CTradeManager::GetInstance();
    CTradeManager* tm2 = CTradeManager::GetInstance();

    // tm1 and tm2 point to the same instance
    Print("Same instance: ", (tm1 == tm2));  // true
}
```

### Factory Pattern

Create objects without specifying exact class:

```mql5
// Abstract product
interface IIndicator
{
    double Calculate();
    void Update();
};

// Concrete products
class CMAIndicator : public IIndicator
{
private:
    int m_handle;

public:
    CMAIndicator() { m_handle = iMA(Symbol(), Period(), 14, 0, MODE_SMA, PRICE_CLOSE); }

    double Calculate() override
    {
        double buffer[];
        CopyBuffer(m_handle, 0, 0, 1, buffer);
        return buffer[0];
    }

    void Update() override { /* Update logic */ }
};

// Factory
class CIndicatorFactory
{
public:
    static IIndicator* CreateIndicator(string type)
    {
        if(type == "MA")
            return new CMAIndicator();
        // Add more types here

        return NULL;
    }
};

void OnStart()
{
    IIndicator* ind = CIndicatorFactory.CreateIndicator("MA");
    if(ind != NULL)
    {
        Print("MA Value: ", ind.Calculate());
        delete ind;
    }
}
```

### Observer Pattern

Subscribe to notifications:

```mql5
// Observer interface
interface IObserver
{
    void Update(double price);
};

// Subject
class CPriceFeed
{
private:
    IObserver* m_observers[];
    double     m_current_price;

public:
    CPriceFeed() { m_current_price = 0; }

    void Attach(IObserver* observer)
    {
        int size = ArraySize(m_observers);
        ArrayResize(m_observers, size + 1);
        m_observers[size] = observer;
    }

    void Notify()
    {
        for(int i = 0; i < ArraySize(m_observers); i++)
        {
            m_observers[i].Update(m_current_price);
        }
    }

    void SetPrice(double price)
    {
        m_current_price = price;
        Notify();
    }
};

// Concrete observer
class CTradingBot : public IObserver
{
private:
    string m_name;

public:
    CTradingBot(string name) : m_name(name) {}

    void Update(double price) override
    {
        Print(m_name, " received price update: ", price);
    }
};

void OnStart()
{
    CPriceFeed feed;
    CTradingBot* bot1 = new CTradingBot("Bot1");
    CTradingBot* bot2 = new CTradingBot("Bot2");

    feed.Attach(bot1);
    feed.Attach(bot2);

    feed.SetPrice(1.1000);  // Both bots notified

    delete bot1;
    delete bot2;
}
```

---

## Common Pitfalls and Solutions

### Pitfall 1: Object Slicing

```mql5
// WRONG: Object slices when passed by value
void ProcessObject(CBase base_obj)  // Slices derived part!
{
    base_obj.VirtualMethod();  // Calls CBase version, not derived!
}

// CORRECT: Pass by reference
void ProcessObject(CBase& base_obj)  // Preserves derived type
{
    base_obj.VirtualMethod();  // Calls correct derived version
}

void OnStart()
{
    CDerived derived_obj;
    ProcessObject(derived_obj);
}
```

### Pitfall 2: Forgetting Virtual Destructor

```mql5
// WRONG: No virtual destructor
class CBase
{
public:
    ~CBase() { Print("Base destructor"); }
};

class CDerived : public CBase
{
private:
    double* m_data;

public:
    CDerived() { m_data = new double[100]; }
    ~CDerived() { delete[] m_data; Print("Derived destructor"); }
};

void OnStart()
{
    CBase* obj = new CDerived();
    delete obj;  // Only CBase destructor called! Memory leak!
}

// CORRECT: Always use virtual destructor for polymorphic classes
class CBase
{
public:
    virtual ~CBase() { Print("Base destructor"); }  // Virtual!
};
```

### Pitfall 3: Circular Dependencies

```mql5
// WRONG: Two classes including each other
// FileA.mqh
#include "FileB.mqh"
class ClassA { ClassB* m_b; };

// FileB.mqh
#include "FileA.mqh"
class ClassB { ClassA* m_a; };  // Compilation error!

// CORRECT: Use forward declarations
// FileA.mqh
class ClassB;  // Forward declaration
class ClassA { ClassB* m_b; };

// FileB.mqh
class ClassA;  // Forward declaration
class ClassB { ClassA* m_a; };
```

### Pitfall 4: Improper Initialization Order

```mql5
// WRONG: Members initialized in declaration order, not list order
class CWrong
{
private:
    int m_b;
    int m_a;

public:
    CWrong() : m_b(10), m_a(m_b)  // m_a initialized first with uninitialized m_b!
    {
        // m_b is still uninitialized when m_a uses it!
    }
};

// CORRECT: Order members by size and dependency
class CCorrect
{
private:
    int m_a;  // Declare first, no dependencies
    int m_b;  // Declare second

public:
    CCorrect() : m_a(10), m_b(m_a)  // Correct order
    {
    }
};
```

### Pitfall 5: Returning References to Locals

```mql5
// WRONG: Returns reference to destroyed local variable
int& GetBadValue()
{
    int local = 42;
    return local;  // Undefined behavior - local destroyed!
}

// CORRECT: Return by value or use member/static
int GetGoodValue()
{
    int local = 42;
    return local;  // Returns copy
}

// Or return reference to member
class CHolder
{
private:
    int m_value;

public:
    int& GetValue() { return m_value; }  // Safe - member persists
};
```

---

## Migration Notes from MQL4

### Key Differences

| Feature | MQL4 | MQL5 |
|---------|------|------|
| Classes | No native support | Full OOP with classes |
| Structures | POD only | Can have methods |
| String handling | Limited | Advanced string class |
| Function overloading | No | Yes |
| Default parameters | No | Yes |
| `this` pointer | No | Yes |

### Converting MQL4 Code

**Before (MQL4):**

```mql4
// Structures can only hold data
struct TradeInfo {
    double lots;
    double stoploss;
    double takeprofit;
};

TradeInfo trade;
trade.lots = 0.1;
```

**After (MQL5):**

```mql5
// Classes can encapsulate data and behavior
class CTradeInfo
{
private:
    double m_lots;
    double m_stoploss;
    double m_takeprofit;

public:
    CTradeInfo() : m_lots(0.1), m_stoploss(0), m_takeprofit(0) {}

    void SetLots(double lots) { m_lots = lots; }
    double GetLots() { return m_lots; }

    // Add validation
    bool Validate()
    {
        return (m_lots > 0 && m_stoploss > 0);
    }
};

CTradeInfo trade;
trade.SetLots(0.1);
if(trade.Validate()) { /* ... */ }
```

---

## Performance Considerations

### Virtual Function Overhead

```mql5
// Virtual functions have slight overhead
class CVirtualBase
{
public:
    virtual void Process() { /* ... */ }
};

// Use non-virtual when polymorphism not needed
class CFastClass
{
public:
    void Process() { /* No vtable lookup */ }
};
```

### Memory Pool Pattern

```mql5
// Pre-allocate objects to reduce new/delete overhead
class CObjectPool
{
private:
    CMyClass* m_pool[];
    int       m_next_free;

public:
    CObjectPool(int size)
    {
        ArrayResize(m_pool, size);
        for(int i = 0; i < size; i++)
            m_pool[i] = new CMyClass();
        m_next_free = 0;
    }

    CMyClass* Acquire()
    {
        if(m_next_free >= ArraySize(m_pool))
            return NULL;
        return m_pool[m_next_free++];
    }

    void Release(CMyClass* obj)
    {
        // Return to pool instead of deleting
        // Implement pool management logic
    }

    ~CObjectPool()
    {
        for(int i = 0; i < ArraySize(m_pool); i++)
            delete m_pool[i];
    }
};
```

### Inline Methods

```mql5
// Simple methods defined in class are automatically inlined
class CFastMath
{
public:
    // Inlined - no function call overhead
    double Add(double a, double b) { return a + b; }

    // Complex method - better defined outside
    void ComplexOperation();

    // Or use 'inline' keyword
    inline double Multiply(double a, double b) { return a * b; }
};
```

---

## Best Practices

### Design Principles

1. **Encapsulation**
   - Make data members `private`
   - Provide public accessor methods
   - Hide implementation details

2. **Inheritance**
   - Use for "is-a" relationships
   - Prefer composition over inheritance
   - Declare virtual destructors for base classes

3. **Polymorphism**
   - Use virtual functions for runtime dispatch
   - Override virtual methods with `override` keyword
   - Use interfaces for pure contracts

4. **Memory Management**
   - Always initialize pointers to `NULL`
   - Check for `NULL` before dereferencing
   - Match every `new` with `delete`
   - Use RAII (Resource Acquisition Is Initialization)

### Naming Conventions

```mql5
class COrderManager  // Classes start with C
{
private:
    int    m_order_id;      // Member variables: m_prefix
    double m_entry_price;

public:
    bool    CreateOrder();  // Methods: PascalCase
    int     GetOrderId() const;
};
```

### Error Handling

```mql5
class CSafeOperation
{
private:
    int m_handle;

public:
    bool OpenFile(string filename)
    {
        m_handle = FileOpen(filename, FILE_READ|FILE_WRITE);

        if(m_handle == INVALID_HANDLE)
        {
            Print("Error opening file: ", GetLastError());
            return false;
        }

        return true;
    }

    void CloseFile()
    {
        if(m_handle != INVALID_HANDLE)
        {
            FileClose(m_handle);
            m_handle = INVALID_HANDLE;
        }
    }
};
```

### Performance Tips

1. **Pass by reference** for large objects:
   ```mql5
   void ProcessObject(const CBigObject& obj);  // Efficient
   void ProcessObject(CBigObject obj);         // Copies object
   ```

2. **Use initialization lists** in constructors:
   ```mql5
   CFastClass(int x) : m_x(x) {}  // Direct initialization
   ```

3. **Prevent unnecessary copying** with `delete` specifier:
   ```mql5
   void operator=(const MyClass&) = delete;  // Disable assignment
   ```

4. **Use const** for read-only methods:
   ```mql5
   int GetValue() const { return m_value; }
   ```

---

## See Also

### Official Documentation
- [MQL5 Structures and Classes](https://www.mql5.com/en/docs/basis/types/classes)
- [MQL5 Object-Oriented Programming](https://www.mql5.com/en/docs/basis/oop)

### Related Reference Files
- [Trading Functions](trading_functions.md)
- [String Functions](strings.md)
- [Indicators](indicators.md)

### Additional Resources
- **Object-Oriented Design Patterns**: Singleton, Factory, Observer
- **MQL5 Standard Library**: Check `MQL5/Include` directory
- **Code Samples**: MQL5 Community for real-world implementations