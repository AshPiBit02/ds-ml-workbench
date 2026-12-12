"""EDA workflow, data grain, and first-pass inspection.

Commit message: Add Week 7 EDA workflow and first inspection notes

Theory
------
Exploratory data analysis is an iterative process, not a sequence of plots.
It starts by defining the question and the unit represented by each row.
Inspection then checks whether the data's structure, types, missingness, and
coverage make the question answerable.

Keep the raw source unchanged. An observation can be flagged for investigation
without being declared erroneous. Record the sample size used by each later
analysis because missing values may make it differ from the table row count.

Practical
---------
Run from the repository root or execute this file directly. The shared loader
downloads the original Palmer Penguins CSV and retains its missing values.
"""

from dataset import load_penguins


penguins = load_penguins()


# 1. Establish the data grain and basic structure.
print("Rows and columns:", penguins.shape)
print("Columns:", penguins.columns.tolist())
print("\nFirst five observations:")
print(penguins.head())
print("\nRandom sample:")
print(penguins.sample(min(5, len(penguins)), random_state=42))


# 2. Inspect storage types and non-missing counts.
print("\nDataFrame information:")
penguins.info()
print("\nDtypes:")
print(penguins.dtypes)


# 3. Quantify missing values rather than relying on a visual scan.
missing_profile = (
    penguins.isna()
    .agg(["sum", "mean"])
    .T.rename(columns={"sum": "missing_count", "mean": "missing_fraction"})
    .sort_values("missing_fraction", ascending=False)
)
print("\nMissing-value profile:")
print(missing_profile)


# 4. Check exact duplicate rows and potential record identifiers.
print("\nExact duplicate rows:", penguins.duplicated().sum())
print("Rows with any missing value:", penguins.isna().any(axis=1).sum())

# The source does not provide a unique observation ID. Add a separate
# analysis-only row key if tracking rows through transformations is useful.
penguins = penguins.assign(source_row_id=range(len(penguins)))
print("Analysis-only row IDs unique:", penguins["source_row_id"].is_unique)


# 5. Separate variable types for choosing appropriate analyses.
numeric_columns = penguins.select_dtypes(include="number").columns.tolist()
categorical_columns = penguins.select_dtypes(
    include=["object", "category", "bool", "str"]
).columns.tolist()

print("\nNumeric columns:", numeric_columns)
print("Categorical/text columns:", categorical_columns)


# 6. Record questions before drawing conclusions.
questions_to_investigate = [
    "How do body mass and flipper length vary by species?",
    "Are missing measurements concentrated in particular fields or groups?",
    "Does the overall relationship between body mass and flipper length "
    "also appear within each species?",
]
print("\nQuestions to investigate:")
for question in questions_to_investigate:
    print(f"- {question}")


# Important reminders
# - info() describes the loaded table, not whether its contents are correct.
# - Exact duplicate detection is not a substitute for understanding row grain.
# - A row with any missing value can still be valid for an analysis that uses
#   only its observed columns.
# - An exploratory finding should be recorded as an observation plus caveats,
#   not as a causal explanation.
