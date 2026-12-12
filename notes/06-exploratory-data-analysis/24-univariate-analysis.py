"""Univariate EDA for numerical and categorical variables.

Commit message: Add Week 7 univariate EDA theory and examples

Theory
------
Univariate analysis studies one variable at a time.

For numerical variables, describe centre (mean, median), spread (standard
deviation, IQR), range, quantiles, shape, and unusual values. The mean and
standard deviation are sensitive to extreme observations; the median and IQR
are more robust. A histogram shows distribution shape, but its appearance
depends on bin width.

For categorical variables, inspect counts, proportions, category coverage,
and missingness. A large category can dominate a count plot, so proportions
may be more useful when comparing groups of different sizes.

Practical
---------
Summaries use only non-missing values for each variable. The number of
observations can therefore differ between columns.
"""

import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns

from dataset import load_penguins


penguins = load_penguins()
numeric_columns = [
    "bill_length_mm",
    "bill_depth_mm",
    "flipper_length_mm",
    "body_mass_g",
]
categorical_columns = ["species", "island", "sex"]


# 1. Numerical summaries: report usable counts alongside statistics.
numerical_summary = penguins[numeric_columns].describe().T
numerical_summary["missing_count"] = penguins[numeric_columns].isna().sum()
numerical_summary["missing_fraction"] = penguins[numeric_columns].isna().mean()
numerical_summary["iqr"] = (
    numerical_summary["75%"] - numerical_summary["25%"]
)
numerical_summary["skew"] = penguins[numeric_columns].skew()

print("Numerical summary:")
print(numerical_summary.round(2))


# 2. Compare mean and median to notice possible skew or influential values.
centre_comparison = pd.DataFrame(
    {
        "mean": penguins[numeric_columns].mean(),
        "median": penguins[numeric_columns].median(),
    }
)
centre_comparison["mean_minus_median"] = (
    centre_comparison["mean"] - centre_comparison["median"]
)
print("\nMean versus median:")
print(centre_comparison.round(2))


# 3. Categorical frequency tables include missing values explicitly.
for column in categorical_columns:
    counts = penguins[column].value_counts(dropna=False)
    proportions = penguins[column].value_counts(
        dropna=False,
        normalize=True,
    )
    category_summary = pd.DataFrame(
        {"count": counts, "proportion": proportions}
    )
    print(f"\n{column} distribution:")
    print(category_summary)


# 4. A histogram exposes shape, skew, gaps, and possible multiple modes.
fig, axes = plt.subplots(2, 2, figsize=(11, 8))
for column, axis in zip(numeric_columns, axes.flat):
    sns.histplot(data=penguins, x=column, bins="auto", ax=axis)
    axis.set_title(f"Distribution of {column}")
    axis.set_ylabel("Observation count")
fig.tight_layout()
plt.show()


# 5. Proportion plots are easier to compare when category totals differ.
species_proportions = (
    penguins["species"]
    .value_counts(normalize=True, dropna=False)
    .rename_axis("species")
    .reset_index(name="proportion")
)
print("\nSpecies proportions:")
print(species_proportions)


# Important reminders
# - Always report n/missingness with summaries; an average alone hides support.
# - A histogram is descriptive; bin choices can change the visible shape.
# - A high skew statistic or mean-median gap suggests investigation, not proof
#   of an error.
# - Category proportions are relative to the selected sample and missing-value
#   policy.
