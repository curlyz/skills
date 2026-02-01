---
title: String Functions
source: https://www.mql5.com/en/docs/strings
fetched: 2025-02-01
category: Language
---

# String Functions

**Source:** [https://www.mql5.com/en/docs/strings](https://www.mql5.com/en/docs/strings)

**Fetched:** 2025-02-01

---

## Table of Contents

- [Overview](#overview)
- [Functions Reference](#functions-reference)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [See Also](#see-also)

---

## Overview

String functions provide comprehensive text manipulation capabilities for MQL5 programs. These functions enable:

- String searching and comparison
- Text extraction and substitution
- String concatenation and formatting
- Case conversion
- String splitting and joining
- Buffer management

---

## Functions Reference

### String Search and Comparison

#### StringFind

Searches for a substring in a string.

```mql5
int StringFind(
   string string_value,      // String to search in
   string match_substring,   // Substring to search for
   int start_pos=0           // Starting position
);
```

**Return Value:**
- Returns the position of the found substring
- Returns -1 if substring is not found

**Example:**
```mql5
string text = "The quick brown fox";
int position = StringFind(text, "quick");
Print("'quick' found at position: ", position);  // Output: 4

if(StringFind(text, "cat") == -1) {
    Print("'cat' not found");
}
```

---

#### StringCompare

Compares two strings.

```mql5
int StringCompare(
   string string1,  // First string
   string string2   // Second string
);
```

**Return Value:**
- Returns 1 if string1 > string2
- Returns 0 if strings are equal
- Returns -1 if string1 < string2

**Example:**
```mql5
string str1 = "Apple";
string str2 = "Banana";

int result = StringCompare(str1, str2);
if(result < 0) {
    Print(str1, " comes before ", str2);
}
```

---

### String Extraction and Modification

#### StringSubstr

Extracts a substring from a string.

```mql5
string StringSubstr(
   string string_value,  // Source string
   int start_pos,        // Starting position
   int length=EMPTY      // Length of substring to extract
);
```

**Example:**
```mql5
string text = "Hello World";
string substr = StringSubstr(text, 6, 5);
Print(substr);  // Output: "World"

// Get from position to end
string end = StringSubstr(text, 6);
Print(end);  // Output: "World"
```

---

#### StringReplace

Replaces all occurrences of a substring.

```mql5
int StringReplace(
   string& str,            // String to modify (passed by reference)
   string find,            // Substring to find
   string replacement      // Replacement string
);
```

**Return Value:**
Number of replacements made

**Example:**
```mql5
string text = "The cat and the dog";
int count = StringReplace(text, "the", "a");
Print(text);   // Output: "The cat and a dog"
Print("Replacements: ", count);  // Output: 2
```

---

#### StringTrimLeft

Removes leading spaces, tabs, and line feeds.

```mql5
string StringTrimLeft(
   string& string_value  // String to trim
);
```

**Example:**
```mql5
string text = "   Hello";
StringTrimLeft(text);
Print("'", text, "'");  // Output: 'Hello'
```

---

#### StringTrimRight

Removes trailing spaces, tabs, and line feeds.

```mql5
string StringTrimRight(
   string& string_value  // String to trim
);
```

---

### String Concatenation

#### StringAdd

Adds a string to the end of another string.

```mql5
bool StringAdd(
   string& string_value,  // Target string (passed by reference)
   string addition        // String to add
);
```

**Example:**
```mql5
string str = "Hello";
StringAdd(str, " World");
Print(str);  // Output: "Hello World"
```

---

#### StringConcatenate

Forms a string from multiple parameters.

```mql5
string StringConcatenate(
   argument1,  // First parameter
   argument2,  // Second parameter
   ...         // Additional parameters
);
```

**Example:**
```mql5
string result = StringConcatenate("Account: ", AccountInfoInteger(ACCOUNT_LOGIN),
                                  " Balance: ", AccountInfoDouble(ACCOUNT_BALANCE));
Print(result);
```

---

### String Length and Capacity

#### StringLen

Returns the number of characters in a string.

```mql5
int StringLen(
   string string_value  // String
);
```

**Example:**
```mql5
string text = "Hello";
int length = StringLen(text);
Print("Length: ", length);  // Output: 5
```

---

#### StringSetLength

Sets a specified length for a string.

```mql5
bool StringSetLength(
   string& string_value,  // String to modify
   int new_length         // New length
);
```

**Example:**
```mql5
string text = "Hello World";
StringSetLength(text, 5);
Print(text);  // Output: "Hello"
```

---

#### StringBufferLen

Returns the size of the buffer allocated for the string.

```mql5
int StringBufferLen(
   string string_value  // String
);
```

---

#### StringReserve

Reserves a buffer of specified size for a string.

```mql5
bool StringReserve(
   string& string_value,  // String
   uint new_capacity      // Buffer size
);
```

**Note:** Useful for optimizing multiple string concatenations.

---

### Case Conversion

#### StringToUpper

Converts string to uppercase.

```mql5
string StringToUpper(
   string& string_value  // String to convert
);
```

**Example:**
```mql5
string text = "Hello World";
StringToUpper(text);
Print(text);  // Output: "HELLO WORLD"
```

---

#### StringToLower

Converts string to lowercase.

```mql5
string StringToLower(
   string& string_value  // String to convert
);
```

**Example:**
```mql5
string text = "Hello World";
StringToLower(text);
Print(text);  // Output: "hello world"
```

---

### Character Operations

#### StringGetCharacter

Returns the character code at a specified position.

```mql5
ushort StringGetCharacter(
   string string_value,  // String
   int pos               // Character position
);
```

**Example:**
```mql5
string text = "ABC";
ushort code = StringGetCharacter(text, 0);
Print("Character code: ", code);  // Output: 65 (ASCII for 'A')
```

---

#### StringSetCharacter

Changes a character at a specified position.

```mql5
string StringSetCharacter(
   string& string_value,  // String to modify
   int pos,               // Position
   ushort character       // Character code
);
```

**Example:**
```mql5
string text = "ABC";
StringSetCharacter(text, 0, 'X');
Print(text);  // Output: "XBC"
```

---

### String Splitting

#### StringSplit

Splits a string into substrings by a separator.

```mql5
int StringSplit(
   string string_value,      // Source string
   string separator,         // Separator string
   string& result[]          // Array to receive substrings
);
```

**Return Value:**
Number of substrings obtained

**Example:**
```mql5
string text = "Apple,Banana,Orange";
string parts[];
int count = StringSplit(text, ',', parts);

Print("Found ", count, " parts:");
for(int i = 0; i < count; i++) {
    Print(i, ": ", parts[i]);
}
// Output:
// Found 3 parts:
// 0: Apple
// 1: Banana
// 2: Orange
```

---

### String Initialization

#### StringInit

Initializes a string with specified characters.

```mql5
bool StringInit(
   string& string_value,  // String to initialize
   int length=0,          // String length
   ushort character=0     // Character code
);
```

**Example:**
```mql5
string text;
StringInit(text, 10, '*');
Print(text);  // Output: "**********"
```

---

#### StringFill

Fills a string with specified characters.

```mql5
bool StringFill(
   string& string_value,  // String to fill
   ushort character       // Character code
);
```

---

## Practical Examples

### Parse CSV Data

```mql5
void ParseCSVLine(string csvLine) {
    string fields[];
    int count = StringSplit(csvLine, ',', fields);

    Print("CSV Line contains ", count, " fields:");

    for(int i = 0; i < count; i++) {
        // Trim whitespace
        StringTrimLeft(fields[i]);
        StringTrimRight(fields[i]);
        Print("Field ", i, ": '", fields[i], "'");
    }
}

// Usage
ParseCSVLine("EURUSD,1.0850,1.0860,100000");
```

---

### Build Trade Message

```mql5
string BuildTradeMessage(string symbol, double lots, ENUM_ORDER_TYPE type) {
    string typeStr = (type == ORDER_TYPE_BUY) ? "BUY" : "SELL";

    string message = StringConcatenate(
        "Trade Execution:\n",
        "Symbol: ", symbol, "\n",
        "Type: ", typeStr, "\n",
        "Volume: ", DoubleToString(lots, 2), "\n",
        "Time: ", TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS)
    );

    return message;
}
```

---

### Validate and Format Input

```mql5
string FormatPriceInput(string input) {
    // Trim whitespace
    StringTrimLeft(input);
    StringTrimRight(input);

    // Check if empty
    if(StringLen(input) == 0) {
        return "0.00000";
    }

    // Remove non-numeric characters except decimal point
    string result = "";
    for(int i = 0; i < StringLen(input); i++) {
        ushort ch = StringGetCharacter(input, i);
        if((ch >= '0' && ch <= '9') || ch == '.') {
            StringAdd(result, ShortToString(ch));
        }
    }

    return result;
}
```

---

### Search for Multiple Keywords

```mql5
bool ContainsAnyKeyword(string text, string keywords[], int keywordCount) {
    StringToLower(text);  // Case-insensitive search

    for(int i = 0; i < keywordCount; i++) {
        string keyword = keywords[i];
        StringToLower(keyword);

        if(StringFind(text, keyword) != -1) {
            Print("Found keyword: ", keywords[i]);
            return true;
        }
    }

    return false;
}
```

---

### Build Formatted Table

```mql5
string BuildTableRow(string col1, string col2, string col3) {
    // Fixed column widths
    const int COL1_WIDTH = 15;
    const int COL2_WIDTH = 15;
    const int COL3_WIDTH = 20;

    string row = col1;

    // Pad columns with spaces
    while(StringLen(row) < COL1_WIDTH) {
        StringAdd(row, " ");
    }

    StringAdd(row, col2);
    while(StringLen(row) < COL1_WIDTH + COL2_WIDTH) {
        StringAdd(row, " ");
    }

    StringAdd(row, col3);

    return row;
}

void PrintTableHeader() {
    Print(BuildTableRow("Symbol", "Position", "Profit"));
    Print(BuildTableRow("-------", "--------", "-----"));
}
```

---

### Safe String Replacement

```mql5
string ReplaceAll(string source, string find, string replace) {
    string result = source;
    int count;

    do {
        count = StringReplace(result, find, replace);
    } while(count > 0);

    return result;
}
```

---

## Best Practices

### 1. Reserve Buffer for Multiple Concatenations

When building strings through multiple concatenations, reserve buffer first:

```mql5
string result;
StringReserve(result, 1000);  // Pre-allocate buffer

for(int i = 0; i < 100; i++) {
    StringAdd(result, "Line " + IntegerToString(i) + "\n");
}
```

---

### 2. Use StringCompare for Case-Sensitive Comparison

```mql5
// Good - case-sensitive
if(StringCompare(str1, str2) == 0) {
    Print("Strings are equal");
}

// For case-insensitive comparison
string s1 = str1; StringToLower(s1);
string s2 = str2; StringToLower(s2);
if(StringCompare(s1, s2) == 0) {
    Print("Strings are equal (case-insensitive)");
}
```

---

### 3. Always Check StringFind Return Value

```mql5
// Good practice
int position = StringFind(text, "pattern");
if(position != -1) {
    Print("Found at position: ", position);
} else {
    Print("Not found");
}
```

---

### 4. Trim User Input

```mql5
string input = GetUserInput();
StringTrimLeft(input);
StringTrimRight(input);

if(StringLen(input) == 0) {
    Print("Empty input");
}
```

---

### 5. Use StringConcatenate for Multiple Parameters

```mql5
// Efficient - single allocation
string message = StringConcatenate("Symbol: ", symbol,
                                  " Price: ", price,
                                  " Time: ", time);

// Less efficient - multiple allocations
string message = "Symbol: " + symbol;
message = message + " Price: " + price;
message = message + " Time: " + time;
```

---

## See Also

- [String Operations (Standard Library)](strings.md) - CString class
- [Conversion Functions](conversion_functions.md) - Type conversions
- [Array Functions](array_functions.md) - Array operations
- [PrintFormat](common_functions.md#printformat) - Formatted output

**Official Documentation:** [MQL5 String Functions](https://www.mql5.com/en/docs/strings)
