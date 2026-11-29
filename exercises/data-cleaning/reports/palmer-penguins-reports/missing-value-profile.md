# Missing Value Profile Report

1. Eleven rows contain at least one missing value. The `sex` column has the highest missing-value count, with missing entries distributed across the dataset.
2. Missing values occur in columns other than `species`, `island`, and `year`.
3. Missingness is concentrated in `sex`, with two additional records (original row labels 3 and 271) missing values across several measurement columns.
4. The records at original row labels 3 and 271 have values for `species`, `island`, and `year`, but are missing the other inspected fields.

## Interpretation notes

- These counts describe the loaded dataset; confirm them against the current source data before using them in a report.
- Missing values in `sex` may have a different cause from incomplete measurement records, so investigate and handle these cases separately.
- Preserve the original row labels when tracing or documenting affected records.
- Do not infer why values are missing or impute them without checking the dataset documentation and analysis requirements.
