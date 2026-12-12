"""Bivariate analysis and group comparisons.

Commit message: Add Week 7 bivariate EDA and group comparison notes

Theory
------
Bivariate analysis asks how two variables vary together. Match the method to
the variable types:

- Numerical + numerical: scatterplots, covariance, or correlation.
- Numerical + categorical: group summaries, boxplots, or strip plots.
- Categorical + categorical: contingency tables and within-group proportions.

A difference between group means is descriptive, not automatically
statistically meaningful or causal. Compare sample counts and distributions,
consider confounders, and examine whether groups have different composition.
An aggregate pattern can differ from within-group patterns (a form of
aggregation bias, sometimes associated with Simpson's paradox).

Practical
---------
The code reports usable counts for each comparison. Plotting functions drop
rows missing the plotted variables, so their sample may be smaller than the
full dataset.
"""

import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns

from dataset import load_penguins


penguins = load_penguins()


# 1. Numerical versus numerical: retain group structure in the plot.
scatter_data = penguins.dropna(
    subset=["flipper_length_mm", "body_mass_g", "species"]
)
print(
    "Rows available for numerical comparison:",
    len(scatter_data),
    "of",
    len(penguins),
)

sns.scatterplot(
    data=scatter_data,
    x="flipper_length_mm",
    y="body_mass_g",
    hue="species",
    style="sex",
)
plt.title("Flipper length and body mass by species")
plt.xlabel("Flipper length (mm)")
plt.ylabel("Body mass (g)")
plt.tight_layout()
plt.show()


# 2. Numerical versus categorical: report counts and robust summaries.
group_summary = (
    penguins.groupby("species", observed=True)["body_mass_g"]
    .agg(
        count="count",
        mean="mean",
        median="median",
        standard_deviation="std",
        q1=lambda values: values.quantile(0.25),
        q3=lambda values: values.quantile(0.75),
    )
)
group_summary["iqr"] = group_summary["q3"] - group_summary["q1"]
print("\nBody mass summary by species:")
print(group_summary.round(2))

sns.boxplot(data=penguins, x="species", y="body_mass_g")
plt.title("Body mass by species")
plt.xlabel("Species")
plt.ylabel("Body mass (g)")
plt.tight_layout()
plt.show()


# 3. Add a second grouping variable and inspect cell sizes.
mass_by_species_and_sex = (
    penguins.groupby(["species", "sex"], observed=True)["body_mass_g"]
    .agg(count="count", median="median", mean="mean")
    .reset_index()
)
print("\nBody mass by species and sex:")
print(mass_by_species_and_sex.round(2))


# 4. Categorical versus categorical: compare counts and row proportions.
species_island_counts = pd.crosstab(
    penguins["species"],
    penguins["island"],
    dropna=False,
)
species_island_row_share = pd.crosstab(
    penguins["species"],
    penguins["island"],
    normalize="index",
    dropna=False,
)
print("\nSpecies by island counts:")
print(species_island_counts)
print("\nIsland proportions within species:")
print(species_island_row_share.round(3))


# Important reminders
# - Use counts alongside group statistics to expose small or uneven groups.
# - Boxplots show medians, quartiles, and flagged points, but hide detailed
#   distribution shape and may be unstable for small samples.
# - Stratifying can reveal heterogeneity that an overall average conceals.
# - Group differences may reflect another variable, selection, or sampling.
# - A scatterplot shows association; it does not identify a causal mechanism.
