# Duplicate and Category Check Report

1. The dataset contains no exact duplicate rows across all columns.
2. The categorical columns have consistent labels in this dataset. `species` contains Adelie, Gentoo, and Chinstrap; `island` contains Biscoe, Dream, and Torgersen. Inspect the current value counts before assuming these are the complete category sets.
3. Invalid or unknown category values should be investigated in the source data before they are removed or normalized.

## Interpretation notes

- Exact duplicates are rows identical across every column. Repeated measurements or repeated values in one column are not necessarily duplicate records.
- Category frequencies depend on the loaded dataset and should be regenerated if the source data changes.
- Standardize whitespace and capitalization only with a documented rule. Preserve missing values and verify that category counts remain meaningful.
