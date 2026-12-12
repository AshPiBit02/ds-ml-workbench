"""Correlation, stratification, and limits of interpretation.

Commit message: Add Week 7 EDA correlation and interpretation notes

Theory
------
Pearson's r describes the direction and strength of a linear association
between two numerical variables. It is sensitive to outliers and can be near
zero when a strong nonlinear pattern exists.

Spearman's rho is the Pearson correlation of ranks. It describes monotonic
association and is less dependent on the original scales, but it does not
capture every nonlinear relationship either.

Correlation does not establish causality. Confounding, reverse causation,
selection bias, measurement error, and chance can all produce misleading
associations. A pooled correlation can differ from correlations within
subgroups because groups differ in their averages or ranges.

Practical
---------
Pandas computes each pairwise correlation using rows that are non-missing for
that pair. The valid sample size can therefore vary across cells; this script
reports a pairwise sample-count matrix with the coefficients.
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
numeric_data = penguins[numeric_columns]


# 1. Pearson and Spearman answer related but different questions.
pearson = numeric_data.corr(method="pearson")
spearman = numeric_data.corr(method="spearman")

print("Pearson correlation matrix:")
print(pearson.round(3))
print("\nSpearman rank-correlation matrix:")
print(spearman.round(3))


# 2. Report how many observations support each pairwise coefficient.
observed = numeric_data.notna().astype(int)
pairwise_counts = observed.T.dot(observed)
print("\nPairwise complete-observation counts:")
print(pairwise_counts)


# 3. Visualize relationships alongside the coefficient summary.
fig, axes = plt.subplots(1, 2, figsize=(13, 5))
sns.heatmap(
    pearson,
    vmin=-1,
    vmax=1,
    center=0,
    annot=True,
    cmap="vlag",
    ax=axes[0],
)
axes[0].set_title("Pearson r")
sns.heatmap(
    spearman,
    vmin=-1,
    vmax=1,
    center=0,
    annot=True,
    cmap="vlag",
    ax=axes[1],
)
axes[1].set_title("Spearman rho")
fig.tight_layout()
plt.show()


# 4. Compare the pooled relationship with within-species relationships.
overall_complete = penguins.dropna(
    subset=["flipper_length_mm", "body_mass_g"]
)
overall_r = overall_complete["flipper_length_mm"].corr(
    overall_complete["body_mass_g"],
    method="pearson",
)

within_species_r = pd.Series(
    {
        species: group["flipper_length_mm"].corr(
            group["body_mass_g"],
            method="pearson",
        )
        for species, group in penguins.groupby("species", observed=True)
    },
    name="pearson_r",
)

print("\nPooled Pearson correlation:", round(overall_r, 3))
print("Within-species Pearson correlations:")
print(within_species_r.round(3))

sns.scatterplot(
    data=overall_complete,
    x="flipper_length_mm",
    y="body_mass_g",
    hue="species",
    alpha=0.75,
)
plt.title("Pooled association may reflect species-level structure")
plt.xlabel("Flipper length (mm)")
plt.ylabel("Body mass (g)")
plt.tight_layout()
plt.show()


# 5. Challenge the interpretation before reporting a correlation.
interpretation_checks = [
    "Is the relationship linear or only monotonic?",
    "Are outliers driving the coefficient?",
    "Do subgroups have different means or ranges?",
    "Could a third variable explain the association?",
    "How many observations support this pair?",
    "Does the pattern have a plausible causal design behind it?",
]
print("\nInterpretation checks:")
for check in interpretation_checks:
    print(f"- {check}")


# Important reminders
# - Correlation is not a causal effect or a prediction guarantee.
# - Inspect a scatterplot before interpreting a coefficient.
# - Pooled associations can conceal subgroup patterns or composition effects.
# - Report sample size and missing-data handling for each coefficient.
# - Avoid universal labels such as "weak" or "strong" without domain context.
