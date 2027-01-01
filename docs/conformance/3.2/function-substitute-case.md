---
cells: ["`function-substitute-case`", "`FUNCTION SUBSTITUTE-CASE`: `SUBSTITUTE` that takes the two cases of a letter as one", "GnuCOBOL", "flagged", "`FUNCTION SUBSTITUTE` with `ANYCASE` in each pair (§2023:15.87, COBOL-2023)"]
---
**The function is `FUNCTION SUBSTITUTE` with `ANYCASE` said for every pair**, at every edition: `SUBSTITUTE-CASE ("Abc-ABC" "abc" "x")` is `x-x`. The replacing text is taken as it is written. The rest of the format, `FIRST` and `LAST` included, is
that of `SUBSTITUTE`. The rule on declarations and on names of the program's own is that of `function-concatenate`.
