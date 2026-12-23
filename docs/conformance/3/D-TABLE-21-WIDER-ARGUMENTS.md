- **D-TABLE-21-WIDER-ARGUMENTS — SMALLEST-ALGEBRAIC and TEST-NUMVAL-C take the arguments of their own rules, not the wider cells of the
  summary table.** This entry speaks for the function summary tables of COBOL-2014 and COBOL-2023. Table 21 (`§2023:15.6`) lists alphanumeric and
  national types for argument-1 of SMALLEST-ALGEBRAIC, but the function's rule is "Argument-1 shall be a data item of category numeric" (`§2023:15.83.3 AR1`),
  where HIGHEST-ALGEBRAIC and LOWEST-ALGEBRAIC say numeric or numeric-edited; a numeric-edited argument is refused (COBOL1516).
  The table lists an alphabetic type for argument-2 of TEST-NUMVAL-C, but that function has the argument rules of NUMVAL-C
  (`§2023:15.94.3 AR1`), which want argument-2 of the class of argument-1 (`§2023:15.68.3`); an alphabetic currency string is refused
  (COBOL1627). The argument rules bind; the table summarizes them.
