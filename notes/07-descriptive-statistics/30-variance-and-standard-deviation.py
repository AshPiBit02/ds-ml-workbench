"""Variance and standard deviation.

Commit message: Add Week 9 variance and standard deviation notes

Theory
------
Variance summarizes squared deviations from a mean. Squaring prevents positive
and negative deviations from cancelling and gives more influence to larger
deviations. Its units are squared, which can make it less intuitive to
interpret.

Standard deviation is the square root of variance and is expressed in the
original units. It describes spread around the mean but is sensitive to
outliers and does not mean every observation lies within one standard
deviation.

For a complete population of size N, divide squared deviations by N. For a
sample of n observations, the conventional unbiased estimator of population
variance divides by n - 1. This correction reflects that the sample mean was
estimated from the same observations and has one degree of freedom used.

Practical
---------
The data below represent illustrative delivery durations in minutes.
"""

import numpy as np


minutes = np.array([18, 20, 20, 22, 23, 24], dtype=float)
n = minutes.size
mean = minutes.mean()
deviations = minutes - mean
squared_deviations = deviations**2
sum_squared_deviations = squared_deviations.sum()


# Manual calculation for the observed values treated as the whole population.
population_variance = sum_squared_deviations / n
population_std = np.sqrt(population_variance)


# Sample estimate of the variance and standard deviation for a broader process.
sample_variance = sum_squared_deviations / (n - 1)
sample_std = np.sqrt(sample_variance)

print("Observations:", minutes)
print("n:", n)
print("Mean:", mean)
print("Deviations:", deviations)
print("Squared deviations:", squared_deviations)
print("Sum of squared deviations:", sum_squared_deviations)

print("\nPopulation variance:", population_variance)
print("Population standard deviation:", population_std)
print("NumPy population variance:", np.var(minutes, ddof=0))
print("NumPy population standard deviation:", np.std(minutes, ddof=0))

print("\nSample variance:", sample_variance)
print("Sample standard deviation:", sample_std)
print("NumPy sample variance:", np.var(minutes, ddof=1))
print("NumPy sample standard deviation:", np.std(minutes, ddof=1))


# Compare the effect of one extreme value on standard deviation.
with_extreme = np.append(minutes, 180.0)
print("\nOriginal sample standard deviation:", np.std(minutes, ddof=1))
print(
    "Sample standard deviation with an extreme observation:",
    np.std(with_extreme, ddof=1),
)


# Important reminders
# - Use ddof=0 for population variance and ddof=1 for conventional sample
#   variance in NumPy.
# - Variance has squared units; standard deviation has the original units.
# - The n - 1 correction is not a universal rule for every dataset. Choose
#   based on whether the values are the full population or a sample estimate.
# - Standard deviation is not a range or a guarantee about individual values.
