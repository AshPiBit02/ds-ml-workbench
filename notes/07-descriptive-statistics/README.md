# Week 9 Descriptive Statistics Notes

## Purpose

This folder introduces descriptive statistics for summarizing observed data.
It covers the population-versus-sample distinction, measures of centre,
quantiles, spread, and robust summaries, with manual calculations checked
using NumPy.

The small arrays in the examples are illustrative measurements, not a
downloaded real-world dataset. They are intentionally small so calculations
can be followed by hand before applying the same ideas to larger datasets.

## Learning goals

- Define the population, sample, and unit of observation for an analysis.
- Distinguish a population parameter from a sample statistic.
- Calculate and interpret mean, median, mode, and quantiles.
- Explain why sample variance uses `n - 1` while population variance uses `n`.
- Interpret variance and standard deviation in their measurement units.
- Compare sensitive summaries with robust alternatives.
- Use outlier rules as investigation flags rather than automatic deletion
rules.
- Verify calculations with NumPy and report missingness and sample size.

## Recommended order

1. `28-population-sample-and-data-grain.py`
2. `29-mean-median-mode-and-quantiles.py`
3. `30-variance-and-standard-deviation.py`
4. `31-robust-summaries-and-outliers.py`

## Setup and execution

Install NumPy and run each example from the repository root:

```bash
python -m pip install numpy
python notes/07-descriptive-statistics/28-population-sample-and-data-grain.py
python notes/07-descriptive-statistics/29-mean-median-mode-and-quantiles.py
python notes/07-descriptive-statistics/30-variance-and-standard-deviation.py
python notes/07-descriptive-statistics/31-robust-summaries-and-outliers.py
```

The files use small illustrative lists so manual calculations can be checked
against NumPy outputs.

## Core workflow

```text
define the population and observation unit
  -> identify the observed sample and missingness
  -> summarize centre
  -> summarize spread and quantiles
  -> inspect unusual values and subgroup structure
  -> state what the summaries can and cannot support
```

## Formula reference

For observations \(x_1, \ldots, x_n\):

- Population mean: \(\mu = \frac{1}{N}\sum_{i=1}^{N}x_i\)
- Sample mean: \(\bar{x} = \frac{1}{n}\sum_{i=1}^{n}x_i\)
- Population variance: \(\sigma^2 = \frac{1}{N}\sum_{i=1}^{N}(x_i-\mu)^2\)
- Sample variance: \(s^2 = \frac{1}{n-1}\sum_{i=1}^{n}(x_i-\bar{x})^2\)
- Standard deviation: square root of the corresponding variance
- Interquartile range: \(IQR = Q_3 - Q_1\)

The choice between population and sample formulas depends on the data and
inferential goal, not on which function is easier to call.

## NumPy convention

NumPy uses `ddof=0` by default for variance and standard deviation, which
corresponds to division by `n`. Use `ddof=1` for the conventional sample
variance and sample standard deviation.

## Commit message

Add Week 9 descriptive statistics overview and formula notes
