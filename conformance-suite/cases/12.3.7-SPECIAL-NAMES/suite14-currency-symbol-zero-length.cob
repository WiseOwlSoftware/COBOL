      *>--- conformance-case
      *> id: suite14-currency-symbol-zero-length
      *> rules: [SR-12.3.7.3-26, 2014-SR-12.3.6.2-26]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_currency_string_with_symbol
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR26: "consisting of a single character"
      *> Literal-8 has length zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WN0BJTF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "EU" PICTURE SYMBOL "".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
