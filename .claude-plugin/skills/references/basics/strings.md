# MQL5 String Functions Reference

Complete reference for string manipulation functions in MQL5.

## Function Index

| Function | Description |
|----------|-------------|
| StringAdd | Adds a string to the end of another string |
| StringBufferLen | Returns the size of buffer allocated for the string |
| StringCompare | Compares two strings |
| StringConcatenate | Forms a string of parameters passed |
| StringFill | Fills out a specified string by selected symbols |
| StringFind | Search for a substring in a string |
| StringGetCharacter | Returns the value of a character at the specified position |
| StringInit | Initializes string by specified symbols and provides the specified string length |
| StringLen | Returns the number of characters in a string |
| StringSetLength | Sets a specified length (in characters) for a string |
| StringReplace | Replaces all the found substrings by a set sequence of symbols |
| StringReserve | Reserves the buffer of a specified size for a string in memory |
| StringSetCharacter | Returns a copy of a string with a changed character at a specified position |
| StringSplit | Gets substrings by a specified separator, returns the number of substrings obtained |
| StringSubstr | Extracts a substring from a text string starting at a specified position |
| StringToLower | Transforms all characters to lowercase |
| StringToUpper | Transforms all characters to uppercase |
| StringTrimLeft | Cuts line feed characters, spaces and tabs from the left part of the string |
| StringTrimRight | Cuts line feed characters, spaces and tabs from the right part of the string |

---

## StringAdd

**Syntax:** `bool StringAdd(string& string_var, const string substring)`

**Description:** Adds a substring to the end of a string. This is an efficient operation for string concatenation.

**Parameters:**
- `string_var` - Reference to the string to which the substring will be added
- `substring` - The substring to add

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
string text = "Hello";
StringAdd(text, " World");
// text now contains "Hello World"
```

**Performance Considerations:**
- More efficient than using the `+` operator for multiple concatenations
- Use in loops where you need to build strings incrementally

---

## StringBufferLen

**Syntax:** `int StringBufferLen(const string string_var)`

**Description:** Returns the size of the buffer allocated for the string, which may be larger than the actual string length.

**Parameters:**
- `string_var` - The string to check

**Return Value:** Returns the buffer size in bytes.

**Notes:**
- The buffer length is always greater than or equal to `StringLen()`
- Useful for understanding memory allocation
- Helps optimize memory usage when working with dynamic strings

---

## StringCompare

**Syntax:** `int StringCompare(const string string1, const string string2, bool case_sensitive = true)`

**Description:** Compares two strings lexicographically.

**Parameters:**
- `string1` - First string to compare
- `string2` - Second string to compare
- `case_sensitive` - Optional. Case sensitivity flag (default: `true`)

**Return Value:**
- `1` - if the first string is greater than the second
- `0` - if the strings are equal
- `-1` - if the first string is less than the second

**Example:**
```mql5
string str1 = "Apple";
string str2 = "Banana";

int result = StringCompare(str1, str2);
// result = -1 (Apple < Banana)

int result2 = StringCompare(str1, str1);
// result2 = 0 (equal)
```

**Usage:**
- Sorting strings alphabetically
- Checking string equality with case-insensitivity option

---

## StringConcatenate

**Syntax:** `string StringConcatenate(const void argument1, const void argument2, ...)`

**Description:** Forms a string from all parameters passed. Converts all arguments to string type and concatenates them.

**Parameters:**
- `argument1, argument2, ...` - Values of any type to concatenate

**Return Value:** Returns the concatenated string.

**Example:**
```mql5
string symbol = "EURUSD";
double bid = 1.1234;
string result = StringConcatenate("Symbol: ", symbol, ", Bid: ", bid);
// result = "Symbol: EURUSD, Bid: 1.1234"
```

**Performance Considerations:**
- More efficient than using `+` operator for multiple concatenations
- Automatic type conversion for numeric types
- Use when building complex strings with multiple variables

---

## StringFill

**Syntax:** `bool StringFill(string& string_var, ushort character)`

**Description:** Fills a specified string with the specified character.

**Parameters:**
- `string_var` - Reference to the string to fill
- `character` - Character code to fill with

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
string text = "Hello";
StringFill(text, '*');
// text now contains "*****"
```

---

## StringFind

**Syntax:** `int StringFind(const string text, const string substring, int start_pos = 0)`

**Description:** Searches for a substring in a string.

**Parameters:**
- `text` - String to search in
- `substring` - Substring to find
- `start_pos` - Optional. Position to start searching from (default: `0`)

**Return Value:** Returns the index of the first occurrence of the substring, or `-1` if not found.

**Example:**
```mql5
string text = "Hello World";
int pos = StringFind(text, "World");
// pos = 6

int notFound = StringFind(text, "xyz");
// notFound = -1
```

**Usage:**
- Checking if a string contains a substring
- Finding the position of text within a string
- Parsing and validation

---

## StringGetCharacter

**Syntax:** `ushort StringGetCharacter(const string string_var, int pos)`

**Description:** Returns the character code (Unicode value) at the specified position in a string.

**Parameters:**
- `string_var` - String to get character from
- `pos` - Character position (0-based index)

**Return Value:** Returns the character code as `ushort`.

**Example:**
```mql5
string text = "ABC";
ushort charCode = StringGetCharacter(text, 0);
// charCode = 65 (ASCII code for 'A')
```

---

## StringInit

**Syntax:** `bool StringInit(string& string_var, int len, ushort character = 0)`

**Description:** Initializes a string with a specified character and length.

**Parameters:**
- `string_var` - Reference to the string to initialize
- `len` - Length of the string to create
- `character` - Optional. Character code to fill with (default: `0`)

**Return Value:** Returns `true` if successful, `false` otherwise.

---

## StringLen

**Syntax:** `int StringLen(const string string_var)`

**Description:** Returns the number of characters in a string.

**Parameters:**
- `string_var` - String to measure

**Return Value:** Returns the number of characters.

**Example:**
```mql5
string text = "Hello";
int len = StringLen(text);
// len = 5
```

**Note:** Returns the number of characters, not bytes. For UTF-8 strings, this counts Unicode characters.

---

## StringSetLength

**Syntax:** `bool StringSetLength(string& string_var, int new_len)`

**Description:** Sets a new length for a string. If the new length is greater, pads with null characters. If smaller, truncates.

**Parameters:**
- `string_var` - Reference to the string to resize
- `new_len` - New length in characters

**Return Value:** Returns `true` if successful, `false` otherwise.

**Example:**
```mql5
string text = "Hello World";
StringSetLength(text, 5);
// text now contains "Hello"
```

---

## StringReplace

**Syntax:** `int StringReplace(string& str, const string find, const string replacement)`

**Description:** Replaces all occurrences of a substring with another substring.

**Parameters:**
- `str` - Reference to the string to modify
- `find` - Substring to find
- `replacement` - Substring to replace with

**Return Value:** Returns the number of replacements made, or `-1` on error.

**Example:**
```mql5
string text = "Hello World, Hello Universe";
int count = StringReplace(text, "Hello", "Hi");
// text = "Hi World, Hi Universe"
// count = 2
```

**Usage:**
- Text replacement and correction
- Template processing
- Data sanitization

---

## StringReserve

**Syntax:** `bool StringReserve(string& string_var, int new_size)`

**Description:** Reserves a buffer of specified size for a string to minimize reallocations during concatenation operations.

**Parameters:**
- `string_var` - Reference to the string
- `new_size` - Buffer size to reserve in characters

**Return Value:** Returns `true` if successful, `false` otherwise.

**Performance Considerations:**
- Use when building large strings incrementally
- Reduces memory reallocation overhead
- Improves performance in loops with string concatenation

**Example:**
```mql5
string text;
StringReserve(text, 1000);  // Reserve space for 1000 characters
// Now append without reallocation
for(int i = 0; i < 100; i++) {
    StringAdd(text, "chunk");
}
```

---

## StringSetCharacter

**Syntax:** `string StringSetCharacter(const string string_var, int pos, ushort character)`

**Description:** Returns a copy of a string with a changed character at the specified position.

**Parameters:**
- `string_var` - Original string
- `pos` - Position to change (0-based)
- `character` - New character code

**Return Value:** Returns a new string with the character changed.

**Example:**
```mql5
string text = "Hello";
string newText = StringSetCharacter(text, 0, 'J');
// newText = "Jello"
```

---

## StringSplit

**Syntax:** `int StringSplit(const string str, const string separator, string& result[])`

**Description:** Splits a string by a separator and returns substrings in an array.

**Parameters:**
- `str` - String to split
- `separator` - Separator to split by
- `result[]` - Array to receive the substrings

**Return Value:** Returns the number of substrings obtained.

**Example:**
```mql5
string text = "apple,banana,orange";
string parts[];
int count = StringSplit(text, ",", parts);
// count = 3
// parts[0] = "apple"
// parts[1] = "banana"
// parts[2] = "orange"
```

**Usage:**
- Parsing CSV data
- Tokenizing strings
- Extracting components from delimited strings

---

## StringSubstr

**Syntax:** `string StringSubstr(const string text, int start_pos, int length = -1)`

**Description:** Extracts a substring from a string starting at the specified position.

**Parameters:**
- `text` - Source string
- `start_pos` - Starting position (0-based)
- `length` - Optional. Number of characters to extract (default: `-1` means to the end)

**Return Value:** Returns the extracted substring.

**Example:**
```mql5
string text = "Hello World";
string sub1 = StringSubstr(text, 6);
// sub1 = "World"

string sub2 = StringSubstr(text, 0, 5);
// sub2 = "Hello"
```

---

## StringToLower

**Syntax:** `string StringToLower(const string text)`

**Description:** Transforms all characters in a string to lowercase.

**Parameters:**
- `text` - String to transform

**Return Value:** Returns a new string with all characters in lowercase.

**Example:**
```mql5
string text = "Hello WORLD";
string lower = StringToLower(text);
// lower = "hello world"
```

---

## StringToUpper

**Syntax:** `string StringToUpper(const string text)`

**Description:** Transforms all characters in a string to uppercase.

**Parameters:**
- `text` - String to transform

**Return Value:** Returns a new string with all characters in uppercase.

**Example:**
```mql5
string text = "Hello World";
string upper = StringToUpper(text);
// upper = "HELLO WORLD"
```

---

## StringTrimLeft

**Syntax:** `string StringTrimLeft(const string text)`

**Description:** Removes line feed characters, spaces, and tabs from the left side of a string.

**Parameters:**
- `text` - String to trim

**Return Value:** Returns a new string with left whitespace removed.

**Example:**
```mql5
string text = "   Hello World";
string trimmed = StringTrimLeft(text);
// trimmed = "Hello World"
```

---

## StringTrimRight

**Syntax:** `string StringTrimRight(const string text)`

**Description:** Removes line feed characters, spaces, and tabs from the right side of a string.

**Parameters:**
- `text` - String to trim

**Return Value:** Returns a new string with right whitespace removed.

**Example:**
```mql5
string text = "Hello World   ";
string trimmed = StringTrimRight(text);
// trimmed = "Hello World"
```

**Combined Trim:**
```mql5
// Trim from both sides
string text = "   Hello World   ";
string trimmed = StringTrimRight(StringTrimLeft(text));
// trimmed = "Hello World"
```

---

## Performance Best Practices

### 1. Use StringConcatenate for Multiple Concatenations
```mql5
// Less efficient
string result = "Value 1: " + IntegerToString(val1) + ", Value 2: " + IntegerToString(val2);

// More efficient
string result = StringConcatenate("Value 1: ", val1, ", Value 2: ", val2);
```

### 2. Reserve Memory for Large Strings
```mql5
string largeText;
StringReserve(largeText, 10000);  // Pre-allocate
for(int i = 0; i < 1000; i++) {
    StringAdd(largeText, "data chunk");
}
```

### 3. Use StringAdd in Loops
```mql5
string result;
for(int i = 0; i < 100; i++) {
    StringAdd(result, "item");
}
```

### 4. Check String Length Before Operations
```mql5
if(StringLen(input) > 0) {
    // Process string
}
```

---

## String Encoding

MQL5 strings are Unicode (UTF-16) strings:
- Each character is 2 bytes (ushort)
- StringLen returns character count, not byte count
- StringBufferLen returns buffer size in bytes
- Compatible with international characters and emojis

---

## Common Use Cases

### Parse CSV Data
```mql5
string csvLine = "EURUSD,1.1234,1.1235,1000000";
string fields[];
int fieldCount = StringSplit(csvLine, ",", fields);

string symbol = fields[0];
double bid = StringToDouble(fields[1]);
double ask = StringToDouble(fields[2]);
long volume = StringToInteger(fields[3]);
```

### Build Formatted Message
```mql5
string symbol = _Symbol;
double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
string message = StringConcatenate("Symbol: ", symbol,
                                   ", Bid: ", DoubleToString(bid, 5));
```

### Validate Input
```mql5
string input = "  user@domain.com  ";
string trimmed = StringTrimRight(StringTrimLeft(input));

if(StringFind(trimmed, "@") > 0) {
    // Valid email format (basic check)
}
```

### Text Replacement
```mql5
string template = "Dear {NAME}, your account balance is {BALANCE}";
StringReplace(template, "{NAME}", clientName);
StringReplace(template, "{BALANCE}", DoubleToString(balance, 2));
```

---

## Conversion Functions

Related conversion functions for working with strings:

| Function | Description |
|----------|-------------|
| IntegerToString | Converts integer to string |
| DoubleToString | Converts double to string with specified precision |
| StringToInteger | Converts string to integer |
| StringToDouble | Converts string to double |
| TimeToString | Converts datetime to string |
| StringToTime | Converts string to datetime |
| EnumToString | Converts enum value to string |
| CharToString | Converts character code to string |

---

## Error Handling

Most string functions return boolean or special values to indicate errors:

```mql5
string text;
if(!StringReserve(text, 1000)) {
    Print("StringReserve failed");
}

int pos = StringFind(text, "substring");
if(pos == -1) {
    Print("Substring not found");
}
```

---

## See Also

- [Array Functions](array_functions.md) - Working with arrays
- [Trading Functions](trading_functions.md) - Trading operations
- [Common Functions](function.md) - General-purpose functions
