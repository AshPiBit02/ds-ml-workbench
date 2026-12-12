"""Distribution shape, unusual observations, and missing-data patterns.

Commit message: Add Week 7 EDA distribution outlier and missingness notes

Theory
------
Distribution analysis examines shape, centre, spread, tails, gaps, and
possible subpopulations. A single summary statistic rarely captures all of
these properties.

An outlier is an observation unusual relative to a chosen reference
distribution. IQR fences (Q1 - 1.5*IQR, Q3 + 1.5*IQR) are a common screening
rule, not a universal definition of error. Investigate units, data-entry
problems, valid extremes, subgroup membership, and measurement context before
excluding or changing a value.

Missingness mechanisms are often described as:

- MCAR: missingness is unrelated to observed or unobserved values.
- MAR: missingness relates to observed data, conditional on what is observed.
- MNAR: missingness still relates to the unobserved value or its process.

These mechanisms generally cannot be established from a missingness table
alone. Document which rows are available for each analysis and consider
whether missingness changes the represented population.

Practical
---------
The code flags possible unusual body-mass values and summarizes missingness
by group. It does not delete or impute observations.
"""

import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns

from dataset import load_penguins


penguins = load_penguins()
measurement_columns = [
    "bill_length_mm",
    "bill_depth_mm",
    "flipper_length_mm",
    "body_mass_g",
]


# 1. Examine spread and tails using quantiles rather than only min/max.
distribution_summary = penguins[measurement_columns].quantile(
    [0.01, 0.05, 0.25, 0.50, 0.75, 0.95, 0.99]
).T
distribution_summary["min"] = penguins[measurement_columns].min()
distribution_summary["max"] = penguins[measurement_columns].max()
print("Measurement quantiles and ranges:")
print(distribution_summary.round(2))


# 2. Use IQR fences as a screening flag for body mass.
body_mass = penguins["body_mass_g"]
q1 = body_mass.quantile(0.25)
q3 = body_mass.quantile(0.75)
iqr = q3 - q1
lower_fence = q1 - 1.5 * iqr
upper_fence = q3 + 1.5 * iqr

possible_outliers = penguins.loc[
    body_mass.notna() & ~body_mass.between(lower_fence, upper_fence),
    ["species", "island", "sex", "body_mass_g", "flipper_length_mm"],
]
print("\nOverall body-mass IQR fences:", lower_fence, upper_fence)
print("Potential flags for investigation:")
print(possible_outliers)


# 3. Compare overall flags with within-species flags.
def flag_iqr_outliers(values: pd.Series) -> pd.Series:
    """Return a boolean IQR-fence flag aligned to the input index."""
    first_quartile = values.quantile(0.25)
    third_quartile = values.quantile(0.75)
    group_iqr = third_quartile - first_quartile
    lower = first_quartile - 1.5 * group_iqr
    upper = third_quartile + 1.5 * group_iqr
    return values.notna() & ~values.between(lower, upper)


penguins["body_mass_iqr_flag_within_species"] = (
    penguins.groupby("species", observed=True)["body_mass_g"]
    .transform(flag_iqr_outliers)
)
print("\nWithin-species body-mass flags:")
print(
    penguins.groupby("species", observed=True)[
        "body_mass_iqr_flag_within_species"
    ].agg(flag_count="sum", records="count")
)

sns.boxplot(data=penguins, x="species", y="body_mass_g")
plt.title("Body mass by species: points are screening flags, not errors")
plt.xlabel("Species")
plt.ylabel("Body mass (g)")
plt.tight_layout()
plt.show()


# 4. Describe missingness overall and by group.
missing_by_column = pd.DataFrame(
    {
        "missing_count": penguins.isna().sum(),
        "missing_fraction": penguins.isna().mean(),
    }
).sort_values("missing_fraction", ascending=False)
print("\nMissingness by column:")
print(missing_by_column)

missing_body_mass_by_species = (
    penguins.assign(body_mass_missing=penguins["body_mass_g"].isna())
    .groupby("species", observed=True)["body_mass_missing"]
    .agg(missing_count="sum", row_count="size", missing_fraction="mean")
)
print("\nBody-mass missingness by species:")
print(missing_body_mass_by_species)


# 5. Compare analysis sample size with full dataset size.
complete_measurement_rows = penguins[measurement_columns].notna().all(axis=1)
print(
    "\nRows complete for all four measurements:",
    int(complete_measurement_rows.sum()),
    "of",
    len(penguins),
)
print("Species counts in full data:")
print(penguins["species"].value_counts(dropna=False))
print("Species counts among complete measurement rows:")
print(penguins.loc[complete_measurement_rows, "species"].value_counts())


# Important reminders
# - IQR fences are screening heuristics and their flags depend on the chosen
#   population and grouping.
# - Group-specific fences can be more relevant when populations differ, but
#   small groups make quantiles unstable.
# - A missingness pattern can suggest questions, but does not prove MCAR, MAR,
#   or MNAR.
# - Complete-case analysis changes the sample; compare who remains.
# - Do not automatically delete, winsorize, or impute flagged values.
