---
title: Classes for Creating Control Panels and Dialogs
source: https://www.mql5.com/en/docs/standardlibrary/controls
fetched: 2025-02-01
section: standardlibrary
category: controls
---

# Classes for Creating Control Panels and Dialogs

**Source:** [https://www.mql5.com/en/docs/standardlibrary/controls](https://www.mql5.com/en/docs/standardlibrary/controls)

**Fetched:** 2025-02-01

## Table of Contents

- [Overview](#overview)
- [Base Classes](#base-classes)
- [Control Classes](#control-classes)
- [Dialog Classes](#dialog-classes)
- [Creating Panels](#creating-panels)
- [See Also](#see-also)

---

::::: top-band
:::: path
::: shortlinks
[MQL5 Reference](/en/docs "MQL5 Reference"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Standard
Library](/en/docs/standardlibrary "Standard Library"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Panels and Dialogs]{.boldenPath} 
:::
::::
:::::

::::::::::::::::: {style="overflow: hidden;"}
:::: {.left-panel .docsTree style="width: 253px;"}
-   [CRect](/en/docs/standardlibrary/controls/crect "CRect"){.nowrap}
-   [CDateTime](/en/docs/standardlibrary/controls/cdatetime "CDateTime"){.nowrap}
-   [CWnd](/en/docs/standardlibrary/controls/cwnd "CWnd"){.nowrap}
-   [CWndObj](/en/docs/standardlibrary/controls/cwndobj "CWndObj"){.nowrap}
-   [CWndContainer](/en/docs/standardlibrary/controls/cwndcontainer "CWndContainer"){.nowrap}
-   [CLabel](/en/docs/standardlibrary/controls/clabel "CLabel"){.nowrap}
-   [CBmpButton](/en/docs/standardlibrary/controls/cbmpbutton "CBmpButton"){.nowrap}
-   [CButton](/en/docs/standardlibrary/controls/cbutton "CButton"){.nowrap}
-   [CEdit](/en/docs/standardlibrary/controls/cedit "CEdit"){.nowrap}
-   [CPanel](/en/docs/standardlibrary/controls/cpanel "CPanel"){.nowrap}
-   [CPicture](/en/docs/standardlibrary/controls/cpicture "CPicture"){.nowrap}
-   [CScroll](/en/docs/standardlibrary/controls/cscroll "CScroll"){.nowrap}
-   [CScrollV](/en/docs/standardlibrary/controls/cscrollv "CScrollV"){.nowrap}
-   [CScrollH](/en/docs/standardlibrary/controls/cscrollh "CScrollH"){.nowrap}
-   [CWndClient](/en/docs/standardlibrary/controls/cwndclient "CWndClient"){.nowrap}
-   [CListView](/en/docs/standardlibrary/controls/clistview "CListView"){.nowrap}
-   [CComboBox](/en/docs/standardlibrary/controls/ccombobox "CComboBox"){.nowrap}
-   [CCheckBox](/en/docs/standardlibrary/controls/ccheckbox "CCheckBox"){.nowrap}
-   [CCheckGroup](/en/docs/standardlibrary/controls/ccheckgroup "CCheckGroup"){.nowrap}
-   [CRadioButton](/en/docs/standardlibrary/controls/cradiobutton "CRadioButton"){.nowrap}
-   [CRadioGroup](/en/docs/standardlibrary/controls/cradiogroup "CRadioGroup"){.nowrap}
-   [CSpinEdit](/en/docs/standardlibrary/controls/cspinedit "CSpinEdit"){.nowrap}
-   [CDialog](/en/docs/standardlibrary/controls/cdialog "CDialog"){.nowrap}
-   [CAppDialog](/en/docs/standardlibrary/controls/cappdialog "CAppDialog"){.nowrap}

::: directHelp
:::
::::

::::::::: docsContainer
::::::: {#help}
# Classes for Creating Control Panels and Dialogs

[This section contains technical details of working with classes for
creation of controls panels and dialogs, as well as description of the
relevant components of the MQL5 standard library.]{.f_Text}

[The use of these classes will save time when developing custom
interactive MQL5 applications, including Expert Advisors and
indicators.]{.f_Text}

[MQL5 Standard Library (in terms of classes for creation of control
panels and dialogs) is placed in the terminal data folder, in the
MQL5\\Include\\Controls.]{.f_Text}

[Find the examples of working with classes in the following
articles:]{.f_Text}

-   [[How to create a graphical panel of any complexity
    level](https://www.mql5.com/en/articles/4503){.weblink
    target="_blank"}]{.f_li}
-   [[Improving Panels: Adding transparency, changing background color
    and inheriting from
    CAppDialog/CWndClient](https://www.mql5.com/en/articles/4575){.weblink
    target="_blank"}]{.f_li}
-   [[Adding a control panel to an indicator or an Expert Advisor in no
    time](https://www.mql5.com/en/articles/2171){.weblink
    target="_blank"}]{.f_li}
-   [[Create your own graphical panels in
    MQL5](https://www.mql5.com/en/articles/345){.weblink
    target="_blank"}]{.f_li}
-   [[Creating active control panels in MQL5 for
    trading](https://www.mql5.com/en/articles/62){.weblink
    target="_blank"}]{.f_li}

[The sample Expert Advisor, which illustrates the operation of these
classes, can be found in MQL5\\Expert\\Examples\\Controls.]{.f_Text}

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Auxiliary structures]{.f_fortable style="font-weight: bold;"}                        [Description]{.f_fortable style="font-weight: bold;"}
  ------------------------------------------------------------------------------------- ---------------------------------------------------------
  [[CRect](/en/docs/standardlibrary/controls/crect){.topiclink}]{.f_fortable}           [Structure of the rectangular area]{.f_fortable}
  [[CDateTime](/en/docs/standardlibrary/controls/cdatetime){.topiclink}]{.f_fortable}   [Structure for working with date and time]{.f_fortable}
:::

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Base classes]{.f_fortable style="font-weight: bold;"}                                        [Description]{.f_fortable style="font-weight: bold;"}
  --------------------------------------------------------------------------------------------- -------------------------------------------------------
  [[CWnd](/en/docs/standardlibrary/controls/cwnd){.topiclink}]{.f_fortable}                     [Base class for all controls]{.f_fortable}
  [[CWndObj](/en/docs/standardlibrary/controls/cwndobj){.topiclink}]{.f_fortable}               [Base class for controls and dialogs]{.f_fortable}
  [[CWndContainer](/en/docs/standardlibrary/controls/cwndcontainer){.topiclink}]{.f_fortable}   [Base class for complex controls]{.f_fortable}
:::

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Simple controls]{.f_fortable style="font-weight: bold;"}                               [Description]{.f_fortable style="font-weight: bold;"}
  --------------------------------------------------------------------------------------- ------------------------------------------------------------------
  [[CLabel](/en/docs/standardlibrary/controls/clabel){.topiclink}]{.f_fortable}           [Control, based on \"Text label\" graphic object]{.f_fortable}
  [[CBmpButton](/en/docs/standardlibrary/controls/cbmpbutton){.topiclink}]{.f_fortable}   [Control, based on \"Bitmap label\" graphic object]{.f_fortable}
  [[CButton](/en/docs/standardlibrary/controls/cbutton){.topiclink}]{.f_fortable}         [Control, based on \"Button\" graphic object]{.f_fortable}
  [[CEdit](/en/docs/standardlibrary/controls/cedit){.topiclink}]{.f_fortable}             [Control, based on \"Edit field\" graphic object]{.f_fortable}
  [[CPanel](/en/docs/standardlibrary/controls/cpanel){.topiclink}]{.f_fortable}           [Control, based on \"Rectangle label\"]{.f_fortable}
  [[CPicture](/en/docs/standardlibrary/controls/cpicture){.topiclink}]{.f_fortable}       [Control, based on \"Bitmap label\"]{.f_fortable}
:::

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Complex controls]{.f_fortable style="font-weight: bold;"}                                  [Description]{.f_fortable style="font-weight: bold;"}
  ------------------------------------------------------------------------------------------- ---------------------------------------------------------------
  [[CScroll](/en/docs/standardlibrary/controls/cscroll){.topiclink}]{.f_fortable}             [Base class of the scroll bar]{.f_fortable}
  [[CScrollV](/en/docs/standardlibrary/controls/cscrollv){.topiclink}]{.f_fortable}           [Vertical scroll bar]{.f_fortable}
  [[CScrollH](/en/docs/standardlibrary/controls/cscrollh){.topiclink}]{.f_fortable}           [Horizontal scroll bar]{.f_fortable}
  [[CWndClient](/en/docs/standardlibrary/controls/cwndclient){.topiclink}]{.f_fortable}       [Base class of the client area with scroll bars]{.f_fortable}
  [[CListView](/en/docs/standardlibrary/controls/clistview){.topiclink}]{.f_fortable}         [List view]{.f_fortable}
  [[CComboBox](/en/docs/standardlibrary/controls/ccombobox){.topiclink}]{.f_fortable}         [Combo box]{.f_fortable}
  [[CCheckBox](/en/docs/standardlibrary/controls/ccheckbox){.topiclink}]{.f_fortable}         [Check box]{.f_fortable}
  [[CCheckGroup](/en/docs/standardlibrary/controls/ccheckgroup){.topiclink}]{.f_fortable}     [Check group]{.f_fortable}
  [[CRadioButton](/en/docs/standardlibrary/controls/cradiobutton){.topiclink}]{.f_fortable}   [Radio button]{.f_fortable}
  [[CRadioGroup](/en/docs/standardlibrary/controls/cradiogroup){.topiclink}]{.f_fortable}     [Radio group]{.f_fortable}
  [[CSpinEdit](/en/docs/standardlibrary/controls/cspinedit){.topiclink}]{.f_fortable}         [Increment/decrement field]{.f_fortable}
  [[CDialog](/en/docs/standardlibrary/controls/cdialog){.topiclink}]{.f_fortable}             [Dialog]{.f_fortable}
  [[CAppDialog](/en/docs/standardlibrary/controls/cappdialog){.topiclink}]{.f_fortable}       [Main dialog of MQL5 application]{.f_fortable}
:::
:::::::

::: {style="height: 1px; overflow: hidden; clear: both;"}
:::
:::::::::

::::: docsNav
::: {style="float: left;"}
[]{.arrow_left
style="margin-right: 4px;"}[CheckOpenShort](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneysizeoptimized/cmoneysizeoptimizedcheckopenshort "CheckOpenShort"){.nowrap}
:::

::: {style="float: right; margin-right: 4px;"}
[CRect](/en/docs/standardlibrary/controls/crect "CRect"){.nowrap}[]{.arrow_right
style="margin-left: 4px;"}
:::
:::::

:::: {.docsNav .docsNav__sub}
::: {#wdausxxqrpvhekbwjrjlhqjghyhesrqqau .rgb5378kzoesc9r9p .rgb5378kzoesc9r9p_docs .g4u1knw3w}
:::
::::
:::::::::::::::::
