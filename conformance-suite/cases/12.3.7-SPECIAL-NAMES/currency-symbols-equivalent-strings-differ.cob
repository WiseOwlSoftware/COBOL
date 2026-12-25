      *>--- conformance-case
      *> id: currency-symbols-equivalent-strings-differ
      *> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: currency-symbol-twice-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR21 (§2014:12.3.6.2 SR21): "No two CURRENCY
      *> SIGN clauses within a single source unit shall specify
      *> equivalent currency symbols unless they specify identical
      *> currency strings."
      *> U and u are equivalent currency symbols (SR20 and its NOTE),
      *> and the two strings differ. A compiler that compares the
      *> symbols as they are written accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06CEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
<<         CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "u".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
