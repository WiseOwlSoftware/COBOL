---
cells: ["`inspect-trailing`", "`INSPECT … TALLYING … FOR TRAILING` and `INSPECT … REPLACING TRAILING … BY`", "Micro Focus and GnuCOBOL", "flagged", "`INSPECT BACKWARD … LEADING` (§2023:14.9.22.4 GR8, COBOL-2023)"]
---
**TRAILING is LEADING seen from the other end**: the contiguous occurrences whose last one ends at the last character of the part inspected, which BEFORE and AFTER limit as for LEADING. An occurrence that another
phrase of the statement has already taken ends the run. `INSPECT X TALLYING N FOR TRAILING SPACES` counts the spaces after the text of X, all of them when X holds nothing else. The word is reserved in every edition (the SIGN
clause has it), so no program has an item of the name.
