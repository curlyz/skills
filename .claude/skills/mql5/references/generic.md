---
title: Generic Data Collections
source: https://www.mql5.com/en/docs/standardlibrary/generic
fetched: 2025-02-01
section: standardlibrary
category: generic
---

# Generic Data Collections

**Source:** [https://www.mql5.com/en/docs/standardlibrary/generic](https://www.mql5.com/en/docs/standardlibrary/generic)

**Fetched:** 2025-02-01

## Table of Contents

- [Overview](#overview)
- [Interfaces](#interfaces)
- [Array Classes](#array-classes)
- [List Classes](#list-classes)
- [Dictionary Classes](#dictionary-classes)
- [Queue Classes](#queue-classes)
- [Stack Classes](#stack-classes)
- [See Also](#see-also)

---

::::: top-band
:::: path
::: shortlinks
[MQL5 Reference](/en/docs "MQL5 Reference"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Standard
Library](/en/docs/standardlibrary "Standard Library"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Generic Data Collections]{.boldenPath} 
:::
::::
:::::

::::::::::::::: {style="overflow: hidden;"}
:::: {.left-panel .docsTree style="width: 253px;"}
-   [ICollection\<T\>](/en/docs/standardlibrary/generic/icollection "ICollection<T>"){.nowrap}
-   [IEqualityComparable\<T\>](/en/docs/standardlibrary/generic/iequalitycomparable "IEqualityComparable<T>"){.nowrap}
-   [IComparable\<T\>](/en/docs/standardlibrary/generic/icomparable "IComparable<T>"){.nowrap}
-   [IComparer\<T\>](/en/docs/standardlibrary/generic/icomparer "IComparer<T>"){.nowrap}
-   [IEqualityComparer\<T\>](/en/docs/standardlibrary/generic/iequalitycomparer "IEqualityComparer<T>"){.nowrap}
-   [IList\<T\>](/en/docs/standardlibrary/generic/ilist "IList<T>"){.nowrap}
-   [IMap\<TKey,TValue\>](/en/docs/standardlibrary/generic/imap "IMap<TKey,TValue>"){.nowrap}
-   [ISet\<T\>](/en/docs/standardlibrary/generic/iset "ISet<T>"){.nowrap}
-   [CDefaultComparer\<T\>](/en/docs/standardlibrary/generic/cdefaultcomparer "CDefaultComparer<T>"){.nowrap}
-   [CDefaultEqualityComparer\<T\>](/en/docs/standardlibrary/generic/cdefaultequalitycomparer "CDefaultEqualityComparer<T>"){.nowrap}
-   [CRedBlackTreeNode\<T\>](/en/docs/standardlibrary/generic/credblacktreenode "CRedBlackTreeNode<T>"){.nowrap}
-   [CLinkedListNode\<T\>](/en/docs/standardlibrary/generic/clinkedlistnode "CLinkedListNode<T>"){.nowrap}
-   [CKeyValuePair\<TKey,TValue\>](/en/docs/standardlibrary/generic/ckeyvaluepair "CKeyValuePair<TKey,TValue>"){.nowrap}
-   [CArrayList\<T\>](/en/docs/standardlibrary/generic/carraylist "CArrayList<T>"){.nowrap}
-   [CHashMap\<TKey,TValue\>](/en/docs/standardlibrary/generic/chashmap "CHashMap<TKey,TValue>"){.nowrap}
-   [CHashSet\<T\>](/en/docs/standardlibrary/generic/chashset "CHashSet<T>"){.nowrap}
-   [CLinkedList\<T\>](/en/docs/standardlibrary/generic/clinkedlist "CLinkedList<T>"){.nowrap}
-   [CQueue\<T\>](/en/docs/standardlibrary/generic/cqueue "CQueue<T>"){.nowrap}
-   [CRedBlackTree\<T\>](/en/docs/standardlibrary/generic/credblacktree "CRedBlackTree<T>"){.nowrap}
-   [CSortedMap\<TKey,
    TValue\>](/en/docs/standardlibrary/generic/csortedmap "CSortedMap<TKey, TValue>")
-   [CSortedSet\<T\>](/en/docs/standardlibrary/generic/csortedset "CSortedSet<T>"){.nowrap}
-   [CStack\<T\>](/en/docs/standardlibrary/generic/cstack "CStack<T>"){.nowrap}
-   [ArrayBinarySearch\<T\>](/en/docs/standardlibrary/generic/arraybinarysearch "ArrayBinarySearch<T>"){.nowrap}
-   [ArrayIndexOf\<T\>](/en/docs/standardlibrary/generic/arrayindexof "ArrayIndexOf<T>"){.nowrap}
-   [ArrayLastIndexOf\<T\>](/en/docs/standardlibrary/generic/arraylastindexof "ArrayLastIndexOf<T>"){.nowrap}
-   [ArrayReverse\<T\>](/en/docs/standardlibrary/generic/arrayreverse "ArrayReverse<T>"){.nowrap}
-   [Compare](/en/docs/standardlibrary/generic/compare "Compare"){.nowrap}
-   [Equals\<T\>](/en/docs/standardlibrary/generic/equals "Equals<T>"){.nowrap}
-   [GetHashCode](/en/docs/standardlibrary/generic/gethashcode "GetHashCode"){.nowrap}

::: directHelp
:::
::::

::::::: docsContainer
::::: {#help}
# Generic Data Collections

[The library provides classes and interfaces that define generic
collections, which allow users to create strongly typed collections.
These collections provide greater convenience and data handling
performance than non-generic typed collections.]{.f_Text}

[The library is available in the Include\\Generic folder of the terminal
working directory.]{.f_Text}

[Objects:]{.f_Text}

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Object]{.f_fortable style="font-weight: bold;"}                                                                   [Description]{.f_fortable style="font-weight: bold;"}                                                                                                                    [Type]{.f_fortable style="font-weight: bold;"}
  ------------------------------------------------------------------------------------------------------------------ ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ ------------------------------------------------
  [[ICollection](/en/docs/standardlibrary/generic/icollection){.topiclink}]{.f_fortable}                             [Interface for implementing generic data collections]{.f_fortable}                                                                                                       [INTERFACE]{.f_fortable}
  [[IEqualityComparable](/en/docs/standardlibrary/generic/iequalitycomparable){.topiclink}]{.f_fortable}             [Interface for implementing objects that can be compared]{.f_fortable}                                                                                                   [INTERFACE]{.f_fortable}
  [[IComparable](/en/docs/standardlibrary/generic/icomparable){.topiclink}]{.f_fortable}                             [Interface for implementing objects that can be compared in terms of \"greater than, less than or equal to\"]{.f_fortable}                                               [INTERFACE]{.f_fortable}
  [[IComparer](/en/docs/standardlibrary/generic/icomparer){.topiclink}]{.f_fortable}                                 [Interface for implementing a generic class that compares two object of the T type, whether one is \"greater than, less than or equal to\" the other one]{.f_fortable}   [INTERFACE]{.f_fortable}
  [[IEqualityComparer](/en/docs/standardlibrary/generic/iequalitycomparer){.topiclink}]{.f_fortable}                 [Interface for implementing a generic class that compares two object of the T type for equality]{.f_fortable}                                                            [INTERFACE]{.f_fortable}
  [[IList](/en/docs/standardlibrary/generic/ilist){.topiclink}]{.f_fortable}                                         [Interface for implementing generic data lists]{.f_fortable}                                                                                                             [INTERFACE]{.f_fortable}
  [[IMap](/en/docs/standardlibrary/generic/imap){.topiclink}]{.f_fortable}                                           [Interface for implementing generic collections of key/value pairs]{.f_fortable}                                                                                         [INTERFACE]{.f_fortable}
  [[ISet](/en/docs/standardlibrary/generic/iset){.topiclink}]{.f_fortable}                                           [Interface for implementing generic data sets]{.f_fortable}                                                                                                              [INTERFACE]{.f_fortable}
  [[CDefaultComparer](/en/docs/standardlibrary/generic/cdefaultcomparer){.topiclink}]{.f_fortable}                   [A helper class that implements the IComparer\<T\> generic interface based on Compare global methods]{.f_fortable}                                                       [CLASS]{.f_fortable}
  [[CDefaultEqualityComparer](/en/docs/standardlibrary/generic/cdefaultequalitycomparer){.topiclink}]{.f_fortable}   [A helper class that implements the IEqualityComparer\<T\> generic interface using Equals\<T\> and GetHashCode global methods]{.f_fortable}                              [CLASS]{.f_fortable}
  [[CArrayList](/en/docs/standardlibrary/generic/carraylist){.topiclink}]{.f_fortable}                               [A generic class that implements the IList\<T\> interface]{.f_fortable}                                                                                                  [CLASS]{.f_fortable}
  [[CKeyValuePair](/en/docs/standardlibrary/generic/ckeyvaluepair){.topiclink}]{.f_fortable}                         [The class implements the key/value pair]{.f_fortable}                                                                                                                   [CLASS]{.f_fortable}
  [[CHashMap](/en/docs/standardlibrary/generic/chashmap){.topiclink}]{.f_fortable}                                   [A generic class that implements the IMap\<TKey, TValue\> interface]{.f_fortable}                                                                                        [CLASS]{.f_fortable}
  [[CHashSet](/en/docs/standardlibrary/generic/chashset){.topiclink}]{.f_fortable}                                   [A generic class that implements the ISet\<T\> interface]{.f_fortable}                                                                                                   [CLASS]{.f_fortable}
  [[CLinkedListNode](/en/docs/standardlibrary/generic/clinkedlistnode){.topiclink}]{.f_fortable}                     [A helper class for implementing the CLinkedListNode\<T\> class]{.f_fortable}                                                                                            [CLASS]{.f_fortable}
  [[CLinkedList](/en/docs/standardlibrary/generic/clinkedlist){.topiclink}]{.f_fortable}                             [A generic class that implements the ICollection\<T\> interface]{.f_fortable}                                                                                            [CLASS]{.f_fortable}
  [[CQueue](/en/docs/standardlibrary/generic/cqueue){.topiclink}]{.f_fortable}                                       [A generic class that implements the ICollection\<T\> interface]{.f_fortable}                                                                                            [CLASS]{.f_fortable}
  [[CRedBlackTreeNode](/en/docs/standardlibrary/generic/credblacktreenode){.topiclink}]{.f_fortable}                 [A helper class used in implementing the CRedBlackTree\<T\> class]{.f_fortable}                                                                                          [CLASS]{.f_fortable}
  [[CRedBlackTree](/en/docs/standardlibrary/generic/credblacktree){.topiclink}]{.f_fortable}                         [A generic class that implements the ICollection\<T\> interface]{.f_fortable}                                                                                            [CLASS]{.f_fortable}
  [[CSortedMap](/en/docs/standardlibrary/generic/csortedmap){.topiclink}]{.f_fortable}                               [A generic class that implements the IMap\<TKey, TValue\> interface]{.f_fortable}                                                                                        [CLASS]{.f_fortable}
  [[CSortedSet](/en/docs/standardlibrary/generic/csortedset){.topiclink}]{.f_fortable}                               [A generic class that implements the ISet\<T\> interface]{.f_fortable}                                                                                                   [CLASS]{.f_fortable}
  [[CStack](/en/docs/standardlibrary/generic/cstack){.topiclink}]{.f_fortable}                                       [A generic class that implements the ICollection\<T\> interface]{.f_fortable}                                                                                            [CLASS]{.f_fortable}
:::

[Global methods:]{.f_Text}

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Method]{.f_fortable style="font-weight: bold;"}                                                     [Description]{.f_fortable style="font-weight: bold;"}
  ---------------------------------------------------------------------------------------------------- -------------------------------------------------------------------------------------------------------------------------------------------------------
  [[ArrayBinarySearch](/en/docs/standardlibrary/generic/arraybinarysearch){.topiclink}]{.f_fortable}   [Searches for the specified value in an ascending-sorted one-dimensional array using the IComparable\<T\> interface to compare elements]{.f_fortable}
  [[ArrayIndexOf](/en/docs/standardlibrary/generic/arrayindexof){.topiclink}]{.f_fortable}             [Searches for the first occurrence of a value in a one-dimensional array]{.f_fortable}
  [[ArrayLastIndexOf](/en/docs/standardlibrary/generic/arraylastindexof){.topiclink}]{.f_fortable}     [Searches for the last occurrence of a value in a one-dimensional array]{.f_fortable}
  [[ArrayReverse](/en/docs/standardlibrary/generic/arrayreverse){.topiclink}]{.f_fortable}             [Changes the sequence of elements in a one-dimensional array]{.f_fortable}
  [[Compare](/en/docs/standardlibrary/generic/compare){.topiclink}]{.f_fortable}                       [Compares two values, whether one of them is greater than, less than or equal to the other one]{.f_fortable}
  [[Equals](/en/docs/standardlibrary/generic/equals){.topiclink}]{.f_fortable}                         [Compares two values ​​for equality]{.f_fortable}
  [[GetHashCode](/en/docs/standardlibrary/generic/gethashcode){.topiclink}]{.f_fortable}               [Calculates the hash code value]{.f_fortable}
:::
:::::

::: {style="height: 1px; overflow: hidden; clear: both;"}
:::
:::::::

::::: docsNav
::: {style="float: left;"}
[]{.arrow_left
style="margin-right: 4px;"}[Type](/en/docs/standardlibrary/datastructures/ctree/ctreetype "Type"){.nowrap}
:::

::: {style="float: right; margin-right: 4px;"}
[ICollection\<T\>](/en/docs/standardlibrary/generic/icollection "ICollection<T>"){.nowrap}[]{.arrow_right
style="margin-left: 4px;"}
:::
:::::

:::: {.docsNav .docsNav__sub}
::: {#wdausxxqrpvhekbwjrjlhqjghyhesrqqau .rgb5378kzoesc9r9p .rgb5378kzoesc9r9p_docs .g4u1knw3w}
:::
::::
:::::::::::::::
