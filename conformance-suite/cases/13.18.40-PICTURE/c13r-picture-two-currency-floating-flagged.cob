      *>--- conformance-case
      *> id: c13r-picture-two-currency-floating-flagged
      *> rules: [2002-SR-13.16.38.2-25, 2014-SR-13.18.40.2-26,
      *>     SR-13.18.40.3-28]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-currency-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR28 "when the currency symbol is used as the
      *> floating insertion symbol, all occurrences of the currency
      *> symbol within character-string-1 shall be equivalent
      *> characters."
      *> The floating insertion string of U holds a $, another currency
      *> symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RCUTW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  C1 PIC UU$9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
