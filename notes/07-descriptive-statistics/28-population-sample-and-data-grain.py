"""Population, sample, and unit of observation.

Commit message: Add Week 9 population sample and data grain notes

Theory
------
A population is the complete set of units relevant to a question. A sample is
the subset observed or measured. A parameter describes a population; a
statistic describes a sample.

The unit of observation is what one record represents. For example, rows
might represent individual delivery trips, customers, or customer-months.
Changing the unit changes the meaning of counts, means, and variability.

If every member of a finite population of interest has been measured, a
population summary may be appropriate. If the observed records are intended
to inform a broader population, sample statistics are typically used. A large
sample does not fix selection bias, measurement errors, or incomplete
coverage.

Practical
---------
The values below represent response times in minutes for a small sample of
service requests. The population is not known to be fully observed.
"""

import numpy as np


# One value represents the response time for one service request.
observed_minutes = np.array([18, 22, 24, 27, 29, 34], dtype=float)
n = observed_minutes.size

print("Observation unit: one service request")
print("Observed sample size:", n)
print("Sample mean:", observed_minutes.mean())


# If these six requests were the entire population of interest:
population_mean = observed_minutes.sum() / n
population_variance = ((observed_minutes - population_mean) ** 2).sum() / n


# If these six requests are a sample used to estimate a broader process:
sample_mean = observed_minutes.sum() / n
sample_variance = ((observed_minutes - sample_mean) ** 2).sum() / (n - 1)

print("Population mean for these six requests:", population_mean)
print("Population variance for these six requests:", population_variance)
print("Sample mean estimate:", sample_mean)
print("Sample variance estimate:", sample_variance)
print("NumPy sample variance check:", np.var(observed_minutes, ddof=1))


# Mean of customer-level totals is not the same estimand as mean request time.
request_data = np.array(
    [
        [101, 10.0],
        [101, 30.0],
        [101, 50.0],
        [202, 20.0],
    ]
)
request_mean = request_data[:, 1].mean()
customer_means = np.array([30.0, 20.0])
mean_of_customer_means = customer_means.mean()

print("\nRequest-weighted mean:", request_mean)
print("Mean of customer means:", mean_of_customer_means)
print("Requests per customer: customer 101 has 3; customer 202 has 1")


# Important reminders
# - Name the target population and observation unit before summarizing.
# - A sample statistic does not automatically generalize to a population.
# - Sampling design, selection, and missing observations matter.
# - Weighted and unweighted summaries answer different questions.
