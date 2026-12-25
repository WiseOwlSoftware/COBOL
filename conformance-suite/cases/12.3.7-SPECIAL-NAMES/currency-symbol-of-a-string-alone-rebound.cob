      *>--- conformance-case
      *> id: currency-symbol-of-a-string-alone-rebound
      *> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: currency-symbol-of-a-string-alone-rebound-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR21 (§2014:12.3.6.2 SR21): no two CURRENCY
      *> SIGN clauses specify equivalent currency symbols unless
      *> their currency strings are identical. By SR22 the literal
      *> "U" of the first clause, which has no PICTURE SYMBOL
      *> phrase, is both the currency string and the currency
      *> symbol, so the second clause gives U another string. Fails
      *> if only the symbols of PICTURE SYMBOL phrases are
      *> compared. The control has the symbol "W" there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "U"
<<         CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
