---
title: Data Structures
source: https://www.mql5.com/en/docs/standardlibrary/datastructures
fetched: 2025-02-01
section: standardlibrary
category: datastructures
---

# Data Structures

**Source:** [https://www.mql5.com/en/docs/standardlibrary/datastructures](https://www.mql5.com/en/docs/standardlibrary/datastructures)

**Fetched:** 2025-02-01

## Table of Contents

- [Overview](#overview)
- [CArray Classes](#carray-classes)
- [CList Class](#clist-class)
- [CTree Classes](#ctree-classes)
- [Usage Examples](#usage-examples)
- [See Also](#see-also)

---

::::: top-band
:::: path
::: shortlinks
[MQL5 Reference](/en/docs "MQL5 Reference"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Standard
Library](/en/docs/standardlibrary "Standard Library"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Data Collections]{.boldenPath} 
:::
::::
:::::

:::::::::::::: {style="overflow: hidden;"}
:::: {.left-panel .docsTree style="width: 253px;"}
-   [CArray](/en/docs/standardlibrary/datastructures/carray "CArray"){.nowrap}
-   [CArrayChar](/en/docs/standardlibrary/datastructures/carraychar "CArrayChar"){.nowrap}
-   [CArrayShort](/en/docs/standardlibrary/datastructures/carrayshort "CArrayShort"){.nowrap}
-   [CArrayInt](/en/docs/standardlibrary/datastructures/carrayint "CArrayInt"){.nowrap}
-   [CArrayLong](/en/docs/standardlibrary/datastructures/carraylong "CArrayLong"){.nowrap}
-   [CArrayFloat](/en/docs/standardlibrary/datastructures/carrayfloat "CArrayFloat"){.nowrap}
-   [CArrayDouble](/en/docs/standardlibrary/datastructures/carraydouble "CArrayDouble"){.nowrap}
-   [CArrayString](/en/docs/standardlibrary/datastructures/carraystring "CArrayString"){.nowrap}
-   [CArrayObj](/en/docs/standardlibrary/datastructures/carrayobj "CArrayObj"){.nowrap}
-   [CList](/en/docs/standardlibrary/datastructures/clist "CList"){.nowrap}
-   [CTreeNode](/en/docs/standardlibrary/datastructures/ctreenode "CTreeNode"){.nowrap}
-   [CTree](/en/docs/standardlibrary/datastructures/ctree "CTree"){.nowrap}

::: directHelp
:::
::::

:::::: docsContainer
:::: {#help}
# Data Structures

[This section contains the technical details on working with various
data structures (arrays, linked lists, etc.) and description of the
relevant components of the MQL5 Standard Library.]{.f_Text}

[Using classes of data structures will save time when creating custom
data stores of various formats (including composite data
structures).]{.f_Text}

[MQL5 Standard Library (in terms of data sets) is placed in the working
directory of the terminal in the Include\\Arrays folder.]{.f_Text}

## Data Arrays

[Use of classes of dynamic data arrays will save time when creating a
custom data stores of various formats (including multidimensional
arrays).]{.f_Text}

[MQL5 Standard Library (in terms of arrays of data) is located in the
working directory of the terminal in the Include\\Arrays
folder.]{.f_Text}

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Class]{.f_fortable style="font-weight: bold;"}                                                   [Description]{.f_fortable style="font-weight: bold;"}
  ------------------------------------------------------------------------------------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  [[CArray](/en/docs/standardlibrary/datastructures/carray){.topiclink}]{.f_fortable}               [Base class of dynamic data array]{.f_fortable}
  [[CArrayChar](/en/docs/standardlibrary/datastructures/carraychar){.topiclink}]{.f_fortable}       [Dynamic array of char or uchar variables]{.f_fortable}
  [[CArrayShort](/en/docs/standardlibrary/datastructures/carrayshort){.topiclink}]{.f_fortable}     [Dynamic array of short or ushort variables]{.f_fortable}
  [[CArrayInt](/en/docs/standardlibrary/datastructures/carrayint){.topiclink}]{.f_fortable}         [Dynamic array of int or uint variables]{.f_fortable}
  [[CArrayLong](/en/docs/standardlibrary/datastructures/carraylong){.topiclink}]{.f_fortable}       [Dynamic array of long or ulong variables]{.f_fortable}
  [[CArrayFloat](/en/docs/standardlibrary/datastructures/carrayfloat){.topiclink}]{.f_fortable}     [Dynamic array of float variables]{.f_fortable}
  [[CArrayDouble](/en/docs/standardlibrary/datastructures/carraydouble){.topiclink}]{.f_fortable}   [Dynamic array of double variables]{.f_fortable}
  [[CArrayString](/en/docs/standardlibrary/datastructures/carraystring){.topiclink}]{.f_fortable}   [Dynamic array of string variables]{.f_fortable}
  [[CArrayObj](/en/docs/standardlibrary/datastructures/carrayobj){.topiclink}]{.f_fortable}         [Dynamic array of [CObject](/en/docs/standardlibrary/cobject){.topiclink} pointers]{.f_fortable}
  [[CList](/en/docs/standardlibrary/datastructures/clist){.topiclink}]{.f_fortable}                 [Provides the ability to work with a list of instances of [CObject](/en/docs/standardlibrary/cobject){.topiclink} class and its descendants]{.f_fortable}
  [[CTreeNode](/en/docs/standardlibrary/datastructures/ctreenode){.topiclink}]{.f_fortable}         [Provides the ability to work with nodes of the [CTree](/en/docs/standardlibrary/datastructures/ctree){.topiclink} binary tree]{.f_fortable}
  [[CTree](/en/docs/standardlibrary/datastructures/ctree){.topiclink}]{.f_fortable}                 [Provides the ability to work with the binary tree of the [CTreeNode](/en/docs/standardlibrary/datastructures/ctreenode){.topiclink} class instances and its descendants]{.f_fortable}
:::
::::

::: {style="height: 1px; overflow: hidden; clear: both;"}
:::
::::::

::::: docsNav
::: {style="float: left;"}
[]{.arrow_left
style="margin-right: 4px;"}[Type](/en/docs/standardlibrary/cobject/cobjecttype "Type"){.nowrap}
:::

::: {style="float: right; margin-right: 4px;"}
[CArray](/en/docs/standardlibrary/datastructures/carray "CArray"){.nowrap}[]{.arrow_right
style="margin-left: 4px;"}
:::
:::::

:::: {.docsNav .docsNav__sub}
::: {#wdausxxqrpvhekbwjrjlhqjghyhesrqqau .rgb5378kzoesc9r9p .rgb5378kzoesc9r9p_docs .g4u1knw3w}
:::
::::
::::::::::::::
