"""Shared loader for the raw Palmer Penguins dataset used in Week 7 notes."""

import pandas as pd


PENGUINS_URL = (
    "https://raw.githubusercontent.com/allisonhorst/"
    "palmerpenguins/main/inst/extdata/penguins.csv"
)


def load_penguins() -> pd.DataFrame:
    """Load the original CSV without dropping missing values or rows."""
    return pd.read_csv(PENGUINS_URL)
