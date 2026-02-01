# Missing MQL5 Documentation - Quick Reference

**Last Updated:** 2025-02-01

This file provides a quick checklist of missing documentation that needs to be created.

---

## Priority 1: Critical (Create First)

### 1. predefined_variables.md
**Official:** /en/docs/predefined

**Content Needed:**
- _AppliedTo
- _Digits
- _Point
- _LastError
- _Period
- _RandomSeed
- _StopFlag
- _Symbol
- _UninitReason
- _IsX64

**Source:** https://www.mql5.com/en/docs/predefined

---

### 2. global_variables.md
**Official:** /en/docs/globals

**Content Needed:**
- GlobalVariableCheck
- GlobalVariableTime
- GlobalVariableDel
- GlobalVariableTemp
- GlobalVariableName
- GlobalVariablesFlush
- GlobalVariableSet
- GlobalVariableGet
- GlobalVariablesDeleteAll
- GlobalVariablesTotal

**Source:** https://www.mql5.com/en/docs/globals

---

### 3. namespace.md
**Official:** /en/docs/basis/namespace

**Content Needed:**
- Namespace declaration syntax
- Using directive
- Namespace resolution operator
- Code organization best practices

**Source:** https://www.mql5.com/en/docs/basis/namespace

---

## Priority 2: Important

### 4. optimization_frames.md
**Official:** /en/docs/optimization_frames

**Content Needed:**
- Working with optimization results
- Frame functions
- Strategy testing optimization

**Source:** https://www.mql5.com/en/docs/optimization_frames

---

### 5. common_functions.md
**Official:** /en/docs/common

**Content Needed:**
- MessageBox()
- Alert()
- Comment()
- Print()
- Other common utility functions

**Source:** https://www.mql5.com/en/docs/common

---

### 6. mql4_migration.md
**Official:** /en/docs/migration

**Content Needed:**
- Key differences between MQL4 and MQL5
- Migration checklist
- Function equivalents
- Common pitfalls and solutions
- Code examples

**Source:** https://www.mql5.com/en/docs/migration

---

## Priority 3: Enhancements

### 7. error_codes.md (expand existing)
**Official:** /en/docs/constants/errorswarnings

**Content Needed:**
- Complete error code reference
- Error descriptions
- Troubleshooting guide
- Common error scenarios

**Source:** https://www.mql5.com/en/docs/constants/errorswarnings

---

### 8. chart_constants.md
**Official:** /en/docs/constants/chartconstants

**Content Needed:**
- Chart enumeration values
- Chart property constants
- Timeframe constants
- Chart event IDs

**Source:** https://www.mql5.com/en/docs/constants/chartconstants

---

### 9. object_constants.md
**Official:** /en/docs/constants/objectconstants

**Content Needed:**
- Object type constants
- Object properties
- Object enumeration values

**Source:** https://www.mql5.com/en/docs/constants/objectconstants

---

### 10. 3dgraphics.md
**Official:** /en/docs/standardlibrary/3dgraphics

**Content Needed:**
- 3D graphics classes in Standard Library
- DirectX integration classes
- 3D visualization examples

**Source:** https://www.mql5.com/en/docs/standardlibrary/3dgraphics

---

### 11. copencl.md
**Official:** /en/docs/standardlibrary/copencl

**Content Needed:**
- COpenCL class
- OpenCL wrapper methods
- GPU computing examples

**Source:** https://www.mql5.com/en/docs/standardlibrary/copencl

---

## Priority 4: Optional / Low Priority

### 12. function_indices.md
**Official:** /en/docs/function_indices

**Note:** May not need if INDEX.md serves this purpose

---

### 13. constant_indices.md
**Official:** /en/docs/constant_indices

**Note:** May not need if INDEX.md serves this purpose

---

## File Cleanup Needed

### Duplicate Files to Consolidate

1. **matrix_and_vector_methods.md** vs **matrix_vector_methods.md**
   - Keep: matrix_and_vector_methods.md
   - Action: Delete matrix_vector_methods.md

2. **account_info.md** vs **account_information.md**
   - Keep: account_info.md
   - Action: Delete account_information.md

3. **indicators.md** vs **technical_indicators.md**
   - Keep: Both (different content)
   - Action: Add cross-references between them

---

## Action Checklist

- [ ] Create predefined_variables.md
- [ ] Create global_variables.md
- [ ] Create namespace.md
- [ ] Create optimization_frames.md
- [ ] Create common_functions.md
- [ ] Create mql4_migration.md
- [ ] Expand error_codes.md
- [ ] Create chart_constants.md
- [ ] Create object_constants.md
- [ ] Create 3dgraphics.md
- [ ] Create copencl.md
- [ ] Consolidate duplicate files
- [ ] Update INDEX.md with new files
- [ ] Add cross-references between related files
- [ ] Standardize naming conventions

---

## Templates for New Files

When creating new documentation files, use this template:

```markdown
# [Topic Name]

**Source:** https://www.mql5.com/en/docs/[path]
**Last Updated:** [date]

## Overview

[Brief description of what this topic covers]

## Functions/Constants

### FunctionName

**Syntax:** `return_type FunctionName(parameters);`

**Description:** [What it does]

**Parameters:**
- `param1` - [description]
- `param2` - [description]

**Return Value:** [description]

**Example:**
```mql5
[code example]
```

**See Also:**
- [Related link 1]
- [Related link 2]

---

## References

- [Official Documentation](https://www.mql5.com/en/docs/[path])
```

---

**Total Missing Files:** 13
**Total Duplicates to Consolidate:** 2
**Estimated Time to Complete:** 4-6 hours

---
