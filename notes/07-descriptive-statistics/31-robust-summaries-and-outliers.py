"""Robust summaries, outlier screening, and sensitivity analysis.

Commit message: Add Week 9 robust summaries and outlier investigation notes

Theory
------
The mean and standard deviation use magnitudes of all observations and can be
strongly affected by extreme values. The median and interquartile range (IQR)
are more robust because they depend primarily on order and the middle half of
the data.

For Q1 and Q3, IQR = Q3 - Q1. Tukey's 1.5*IQR fences flag values below
Q1 - 1.5*IQR or above Q3 + 1.5*IQR. This is a screening convention, not a
probability statement, a universal definition of an outlier, or evidence that
a value is wrong.

An unusual observation should be investigated in context: check the source,
units, recording process, subgroup, and domain meaning. Removing or changing
it can hide valid variation and alter conclusions. Sensitivity analysis
compares results with defensible alternatives without pretending one choice
is automatically correct.

Practical
---------
Two illustrative response-time samples are used to compare sensitive and
robust summaries before and after a single extreme value is introduced.
"""

import numpy as np


response_minutes = np.array([18, 19, 20, 20, 21, 22, 23, 24, 26], dtype=float)
response_minutes_extreme = np.append(response_minutes, 180.0)


def describe(values: np.ndarray, label: str) -> None:
    """Print robust and non-robust measures plus IQR screening flags."""
    q1, median, q3 = np.quantile(values, [0.25, 0.50, 0.75])
    iqr = q3 - q1
    lower_fence = q1 - 1.5 * iqr
    upper_fence = q3 + 1.5 * iqr
    flagged = values[(values < lower_fence) | (values > upper_fence)]

    print(f"\n{label}")
    print("n:", values.size)
    print("mean:", values.mean())
    print("median:", median)
    print("population standard deviation:", values.std(ddof=0))
    print("sample standard deviation:", values.std(ddof=1))
    print("Q1, Q3, IQR:", q1, q3, iqr)
    print("IQR screening fences:", lower_fence, upper_fence)
    print("Flagged values for investigation:", flagged.tolist())


describe(response_minutes, "Original response times")
describe(response_minutes_extreme, "Response times with an extreme value")


# Compare subgroup-aware screening with pooled screening.
grouped_measurements = {
    "Group A": np.array([18, 19, 20, 21, 22, 23], dtype=float),
    "Group B": np.array([45, 48, 50, 51, 53, 55], dtype=float),
}
pooled = np.concatenate(list(grouped_measurements.values()))

pooled_q1, pooled_q3 = np.quantile(pooled, [0.25, 0.75])
pooled_iqr = pooled_q3 - pooled_q1
pooled_fences = (
    pooled_q1 - 1.5 * pooled_iqr,
    pooled_q3 + 1.5 * pooled_iqr,
)

print("\nPooled screening fences:", pooled_fences)
for group_name, values in grouped_measurements.items():
    q1, q3 = np.quantile(values, [0.25, 0.75])
    group_iqr = q3 - q1
    group_fences = (
        q1 - 1.5 * group_iqr,
        q3 + 1.5 * group_iqr,
    )
    print(
        group_name,
        "median:",
        np.median(values),
        "pooled-fence flags:",
        values[(values < pooled_fences[0]) | (values > pooled_fences[1])].tolist(),
        "within-group fences:",
        group_fences,
    )


# Sensitivity comparison: retain the value, then show a robust centre.
print("\nSensitivity to the extreme observation")
print("Mean, original:", response_minutes.mean())
print("Mean, with extreme:", response_minutes_extreme.mean())
print("Median, original:", np.median(response_minutes))
print("Median, with extreme:", np.median(response_minutes_extreme))


# Investigation prompts for a flagged observation:
investigation_checks = [
    "Was the value recorded in the correct units?",
    "Is it a data-entry or sensor problem?",
    "Does it belong to a different subgroup or process?",
    "Is the extreme value valid and important to the question?",
    "How do conclusions change under reasonable summary choices?",
]
print("\nBefore taking action, investigate:")
for check in investigation_checks:
    print(f"- {check}")


# Important reminders
# - Robust does not mean universally correct; it means less sensitive to
#   certain extreme values.
# - IQR fences depend on the sample and may behave poorly in small samples.
# - Pooling different populations can make ordinary subgroup values look
#   unusual or hide unusual values within a subgroup.
# - Flag, investigate, document, then decide whether any action is justified.
