# What to flag
- A changed API handler with no request validation
- A schema change where a reader of the old shape was not updated
- A requirement in the linked spec that the diff does not implement

# What to skip
- Style and naming: the formatter and linter own those
- Anything under src/gen/
- Tests for cases that cannot happen
