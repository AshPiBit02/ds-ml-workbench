"""Mean, median, mode, and quantiles.

Commit message: Add Week 9 measures of centre and quantile notes

Theory
------
The mean uses every value and is sensitive to extreme observations. The
median is the middle ordered value (or the average of the two middle values)
and is more resistant to extreme magnitudes. The mode is the most frequent
value; data can have multiple modes or no uniquely useful mode.

Quantiles divide an ordered distribution into proportions. The median is the
50th percentile; quartiles are the 25th and 75th percentiles. Quantile
interpolation methods can produce slightly different values in small samples,
so state the software convention when exact reproducibility matters.

For a roughly symmetric distribution without influential outliers, mean and
median may be similar. A large gap can suggest skew or influential values,
but does not by itself explain the distribution.

Practical
---------
Both data arrays represent illustrative daily delivery times in minutes.
"""

import numpy as np


delivery_minutes = np.array([18, 20, 20, 22, 23, 24, 26, 27, 30], dtype=float)
delivery_minutes_with_extreme = np.append(delivery_minutes, 180.0)


def report_centre_and_quantiles(values: np.ndarray, label: str) -> None:
    """Print common centre and quantile summaries for a one-dimensional array."""
    unique_values, counts = np.unique(values, return_counts=True)
    maximum_count = counts.max()
    modes = unique_values[counts == maximum_count]

    print(f"\n{label}")
    print("n:", values.size)
    print("mean:", np.mean(values))
    print("median:", np.median(values))
    print("mode(s):", modes.tolist())
    print("Q1, median, Q3:", np.quantile(values, [0.25, 0.50, 0.75]))
    print("10th, 90th percentiles:", np.quantile(values, [0.10, 0.90]))


report_centre_and_quantiles(delivery_minutes, "Original delivery times")
report_centre_and_quantiles(
    delivery_minutes_with_extreme,
    "Delivery times after adding one extreme observation",
)


# Manually verify the original median and mean.
sorted_values = np.sort(delivery_minutes)
middle_index = delivery_minutes.size // 2
manual_median = sorted_values[middle_index]
manual_mean = delivery_minutes.sum() / delivery_minutes.size

print("\nManual verification for original values")
print("Sorted values:", sorted_values)
print("Manual median:", manual_median)
print("Manual mean:", manual_mean)


# Quantile conventions can be configured explicitly.
print(
    "\nLinear-interpolated quartiles:",
    np.quantile(delivery_minutes, [0.25, 0.75], method="linear"),
)
print(
    "Nearest-observation quartiles:",
    np.quantile(delivery_minutes, [0.25, 0.75], method="nearest"),
)


# Important reminders
# - Report n and units with a centre or quantile.
# - The mean can move substantially when an extreme value is added.
# - The median depends on rank, not the magnitude of the largest observation.
# - Mode interpretation depends on variable type and can be non-unique.
# - Quantile estimates depend on the selected interpolation convention.
