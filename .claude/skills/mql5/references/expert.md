---
title: Classes for Creating and Testing Trading Strategies
source: https://www.mql5.com/en/docs/standardlibrary/expertclasses
fetched: 2025-02-01
section: standardlibrary
category: expertclasses
---

# Classes for Creating and Testing Trading Strategies

**Source:** [https://www.mql5.com/en/docs/standardlibrary/expertclasses](https://www.mql5.com/en/docs/standardlibrary/expertclasses)

**Fetched:** 2025-02-01

## Table of Contents

- [Overview](#overview)
- [Base Classes](#base-classes)
- [Strategy Classes](#strategy-classes)
- [Signal Classes](#signal-classes)
- [Money Management Classes](#money-management-classes)
- [See Also](#see-also)

---

::::: top-band
:::: path
::: shortlinks
[MQL5 Reference](/en/docs "MQL5 Reference"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Standard
Library](/en/docs/standardlibrary "Standard Library"){.boldenPath}[]{.arrow_right
style="margin: 0 6px;"}[Strategy Modules]{.boldenPath} 
:::
::::
:::::

::::::::::::::::: {style="overflow: hidden;"}
:::: {.left-panel .docsTree style="width: 253px;"}
-   [Base classes for Expert
    Advisors](/en/docs/standardlibrary/expertclasses/expertbaseclasses "Base classes for Expert Advisors")
-   [Modules of Trade
    Signals](/en/docs/standardlibrary/expertclasses/csignal "Modules of Trade Signals")
-   [Trailing Stop
    Classes](/en/docs/standardlibrary/expertclasses/sampletrailingclasses "Trailing Stop Classes")
-   [Money Management
    Classes](/en/docs/standardlibrary/expertclasses/samplemmclasses "Money Management Classes")

::: directHelp
:::
::::

::::::::: docsContainer
::::::: {#help}
# Classes for Creating and Testing Trading Strategies

[This section contains technical details of working with classes for
creation and testing of trading strategies and description of the
relevant components of the MQL5 standard library.]{.f_Text}

[The use of these classes will save time when creating (and especially
testing) trading strategies.]{.f_Text}

[MQL5 Standard Library (in terms of trading strategies) is placed in the
terminal directory, in the Include\\Expert folder.]{.f_Text}

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Base classes]{.f_fortable style="font-weight: bold;"}                                                                   [Description]{.f_fortable style="font-weight: bold;"}
  ------------------------------------------------------------------------------------------------------------------------ ------------------------------------------------------------
  [[CExpertBase](/en/docs/standardlibrary/expertclasses/expertbaseclasses/cexpertbase){.topiclink}]{.f_fortable}           [Base class for all trading strategy classes]{.f_fortable}
  [[CExpert](/en/docs/standardlibrary/expertclasses/expertbaseclasses/cexpert){.topiclink}]{.f_fortable}                   [Base class for Expert Advisor]{.f_fortable}
  [[CExpertSignal](/en/docs/standardlibrary/expertclasses/expertbaseclasses/cexpertsignal){.topiclink}]{.f_fortable}       [Base class for Trading Signal classes]{.f_fortable}
  [[CExpertTrailing](/en/docs/standardlibrary/expertclasses/expertbaseclasses/cexperttrailing){.topiclink}]{.f_fortable}   [Base class for Trailing Stop classes]{.f_fortable}
  [[CExpertMoney](/en/docs/standardlibrary/expertclasses/expertbaseclasses/cexpertmoney){.topiclink}]{.f_fortable}         [Base class for Money Management classes]{.f_fortable}
:::

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Trading signal classes]{.f_fortable style="font-weight: bold;"}                                                 [Description]{.f_fortable style="font-weight: bold;"}
  ---------------------------------------------------------------------------------------------------------------- -----------------------------------------------------------------------------------------------------------------
  [[CSignalAC](/en/docs/standardlibrary/expertclasses/csignal/signal_ac){.topiclink}]{.f_fortable}                 [The module of signals based on market models of the indicator Accelerator Oscillator.]{.f_fortable}
  [[CSignalAMA](/en/docs/standardlibrary/expertclasses/csignal/signal_ama){.topiclink}]{.f_fortable}               [The module of signals based on market models of the indicator Adaptive Moving Average.]{.f_fortable}
  [[CSignalAO](/en/docs/standardlibrary/expertclasses/csignal/signal_ao){.topiclink}]{.f_fortable}                 [The module of signals based on market models of the indicator Awesome Oscillator.]{.f_fortable}
  [[CSignalBearsPower](/en/docs/standardlibrary/expertclasses/csignal/signal_bears){.topiclink}]{.f_fortable}      [The module of signals based on market models of the oscillator Bears Power.]{.f_fortable}
  [[CSignalBullsPower](/en/docs/standardlibrary/expertclasses/csignal/signal_bulls){.topiclink}]{.f_fortable}      [The module of signals based on market models of the oscillator Bulls Power.]{.f_fortable}
  [[CSignalCCI](/en/docs/standardlibrary/expertclasses/csignal/signal_cci){.topiclink}]{.f_fortable}               [The module of signals based on market models of the oscillator Commodity Channel Index.]{.f_fortable}
  [[CSignalDeM](/en/docs/standardlibrary/expertclasses/csignal/signal_demarker){.topiclink}]{.f_fortable}          [The module of signals based on market models of the oscillator DeMarker.]{.f_fortable}
  [[CSignalDEMA](/en/docs/standardlibrary/expertclasses/csignal/signal_dema){.topiclink}]{.f_fortable}             [The module of signals based on market models of the indicator Double Exponential Moving Average.]{.f_fortable}
  [[CSignalEnvelopes](/en/docs/standardlibrary/expertclasses/csignal/signal_envelopes){.topiclink}]{.f_fortable}   [The module of signals based on market models of the indicator Envelopes.]{.f_fortable}
  [[CSignalFrAMA](/en/docs/standardlibrary/expertclasses/csignal/signal_frama){.topiclink}]{.f_fortable}           [The module of signals based on market models of the indicator Fractal Adaptive Moving Average.]{.f_fortable}
  [[CSignalITF](/en/docs/standardlibrary/expertclasses/csignal/signal_time_filter){.topiclink}]{.f_fortable}       [The module of filtration of signals by time.]{.f_fortable}
  [[CSignalMACD](/en/docs/standardlibrary/expertclasses/csignal/signal_macd){.topiclink}]{.f_fortable}             [The module of signals based on market models of the oscillator MACD.]{.f_fortable}
  [[CSignalMA](/en/docs/standardlibrary/expertclasses/csignal/signal_ma){.topiclink}]{.f_fortable}                 [The module of signals based on market models of the indicator Moving Average.]{.f_fortable}
  [[CSignalSAR](/en/docs/standardlibrary/expertclasses/csignal/signal_sar){.topiclink}]{.f_fortable}               [The module of signals based on market models of the indicator Parabolic SAR.]{.f_fortable}
  [[CSignalRSI](/en/docs/standardlibrary/expertclasses/csignal/signal_rsi){.topiclink}]{.f_fortable}               [The module of signals based on market models of the oscillator Relative Strength Index.]{.f_fortable}
  [[CSignalRVI](/en/docs/standardlibrary/expertclasses/csignal/signal_rvi){.topiclink}]{.f_fortable}               [The module of signals based on market models of the oscillator Relative Vigor Index.]{.f_fortable}
  [[CSignalStoch](/en/docs/standardlibrary/expertclasses/csignal/signal_stochastic){.topiclink}]{.f_fortable}      [The module of signals based on market models of the oscillator Stochastic.]{.f_fortable}
  [[CSignalTRIX](/en/docs/standardlibrary/expertclasses/csignal/signal_trix){.topiclink}]{.f_fortable}             [The module of signals based on market models of the oscillator Triple Exponential Average.]{.f_fortable}
  [[CSignalTEMA](/en/docs/standardlibrary/expertclasses/csignal/signal_tema){.topiclink}]{.f_fortable}             [The module of signals based on market models of the indicator Triple Exponential Moving Average.]{.f_fortable}
  [[CSignalWPR](/en/docs/standardlibrary/expertclasses/csignal/signal_wpr){.topiclink}]{.f_fortable}               [The module of signals based on market models of the oscillator Williams Percent Range.]{.f_fortable}
:::

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Trailing Stop classes]{.f_fortable style="font-weight: bold;"}                                                                    [Description]{.f_fortable style="font-weight: bold;"}
  ---------------------------------------------------------------------------------------------------------------------------------- --------------------------------------------------------------------------------------------------------------
  [[CTrailingFixedPips](/en/docs/standardlibrary/expertclasses/sampletrailingclasses/ctrailingfixedpips){.topiclink}]{.f_fortable}   [This class implements Trailing Stop algorithm based on fixed points]{.f_fortable}
  [[CTrailingMA](/en/docs/standardlibrary/expertclasses/sampletrailingclasses/ctrailingma){.topiclink}]{.f_fortable}                 [This class implements Trailing Stop algorithm based on the values of Moving Average indicator]{.f_fortable}
  [[CTrailingNone](/en/docs/standardlibrary/expertclasses/sampletrailingclasses/ctrailingnone){.topiclink}]{.f_fortable}             [A stub class, it does not use any Trailing Stop algorithm]{.f_fortable}
  [[CTrailingPSAR](/en/docs/standardlibrary/expertclasses/sampletrailingclasses/ctrailingpsar){.topiclink}]{.f_fortable}             [This class implements Trailing Stop algorithm based on the values of Parabolic SAR indicator]{.f_fortable}
:::

::: {style="text-align: justify; text-indent: 0; padding: 0 0 0 0; margin: 8px 17px 7px 17px;"}
  [Money Management classes]{.f_fortable style="font-weight: bold;"}                                                             [Description]{.f_fortable style="font-weight: bold;"}
  ------------------------------------------------------------------------------------------------------------------------------ -----------------------------------------------------------------------------------------------------------------------------------
  [[CMoneyFixedLot](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneyfixedlot){.topiclink}]{.f_fortable}             [A class with an algorithm based on trading with predefined fixed lot size.]{.f_fortable}
  [[CMoneyFixedMargin](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneyfixedmargin){.topiclink}]{.f_fortable}       [A class with an algorithm based on trading with predefined fixed margin.]{.f_fortable}
  [[CMoneyFixedRisk](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneyfixedrisk){.topiclink}]{.f_fortable}           [A class with an algorithm based on trading with predefined risk.]{.f_fortable}
  [[CMoneyNone](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneynone){.topiclink}]{.f_fortable}                     [A class with an algorithm based on trading with minimal allowed lot size.]{.f_fortable}
  [[CMoneySizeOptimized](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneysizeoptimized){.topiclink}]{.f_fortable}   [A class with an algorithm based on trading with variable lot size, depending on the results of the previous deals.]{.f_fortable}
:::

[ ]{.f_Text}
:::::::

::: {style="height: 1px; overflow: hidden; clear: both;"}
:::
:::::::::

::::: docsNav
::: {style="float: left;"}
[]{.arrow_left
style="margin-right: 4px;"}[InfoString](/en/docs/standardlibrary/tradeclasses/cterminalinfo/cterminalinfoinfostring "InfoString"){.nowrap}
:::

::: {style="float: right; margin-right: 4px;"}
[Base classes for Expert
Advisors](/en/docs/standardlibrary/expertclasses/expertbaseclasses "Base classes for Expert Advisors")[]{.arrow_right
style="margin-left: 4px;"}
:::
:::::

:::: {.docsNav .docsNav__sub}
::: {#wdausxxqrpvhekbwjrjlhqjghyhesrqqau .rgb5378kzoesc9r9p .rgb5378kzoesc9r9p_docs .g4u1knw3w}
:::
::::
:::::::::::::::::
