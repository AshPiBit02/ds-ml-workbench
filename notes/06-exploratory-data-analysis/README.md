# Week 7 Exploratory Data Analysis Notes

## Purpose

This folder develops a question-led approach to exploratory data analysis
(EDA). The examples use the raw Palmer Penguins dataset to investigate
variable types, individual distributions, relationships, group differences,
outliers, missingness, and correlation.

EDA is not a checklist for generating as many summaries as possible. It is an
iterative process for learning what the data represents, finding quality
issues, testing plausible explanations, and deciding which questions can be
answered responsibly.

## Learning goals

- Inspect dataset structure, variable types, missing values, and duplicates.
- Summarize numerical and categorical variables using appropriate statistics.
- Examine two-variable relationships while considering group structure.
- Describe distributions, skew, spread, unusual values, and missingness.
- Compare groups without confusing sample size or composition effects.
- Calculate and interpret Pearson and Spearman correlations.
- Distinguish observed patterns from causal claims.
- Record data limitations and questions that require domain knowledge.

## Dataset

The practical files use the original Palmer Penguins CSV:

```text
https://raw.githubusercontent.com/allisonhorst/palmerpenguins/main/inst/extdata/penguins.csv
```

The dataset includes penguin species, island, bill measurements, flipper
length, body mass, sex, and year. The raw source contains missing values;
examples retain them unless a specific calculation requires complete
observations. The helper in `dataset.py` downloads the raw file when called,
so initial execution requires an internet connection.

## Setup and execution

From the repository root, install the libraries used by the practical files
and run them in order:

```bash
python -m pip install pandas matplotlib seaborn
python notes/06-exploratory-data-analysis/23-eda-workflow-and-first-inspection.py
python notes/06-exploratory-data-analysis/24-univariate-analysis.py
python notes/06-exploratory-data-analysis/25-bivariate-analysis-and-group-comparisons.py
python notes/06-exploratory-data-analysis/26-distributions-outliers-and-missingness.py
python notes/06-exploratory-data-analysis/27-correlation-and-interpretation.py
```

Each analysis script can also be run independently. The plotting examples open
figures; close each figure window to continue.

## Recommended order

1. `23-eda-workflow-and-first-inspection.py`
2. `24-univariate-analysis.py`
3. `25-bivariate-analysis-and-group-comparisons.py`
4. `26-distributions-outliers-and-missingness.py`
5. `27-correlation-and-interpretation.py`

## EDA workflow

```text
define a question
  -> inspect source, grain, and types
  -> check quality and missingness
  -> summarize one variable
  -> examine relationships and groups
  -> challenge alternative explanations
  -> record findings, uncertainty, and next checks
```

For each analysis, state the population represented, the unit of observation,
the variables involved, the number of usable records, and any exclusions.
Separate the observation ("body mass differs across the observed species")
from a hypothesis about why it differs, then list evidence needed to evaluate
that hypothesis.

## Important principles

- A plot or statistic describes the observed data; it does not explain why a
  pattern occurred.
- Missingness can change who remains in an analysis. Do not assume it is
  random or harmless.
- IQR fences and z-scores flag unusual observations; they do not prove errors
  or justify automatic deletion.
- Group differences may reflect unequal group sizes, confounding, or
  composition effects.
- Correlation measures association under a particular metric and sample. It
  does not establish causality and may miss nonlinear relationships.
- Pairwise correlations may use different rows if values are missing; report
  the sample size used.

## Commit message

Add Week 7 exploratory data analysis overview
