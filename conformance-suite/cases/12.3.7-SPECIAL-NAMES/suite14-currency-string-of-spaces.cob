      *>--- conformance-case
      *> id: suite14-currency-string-of-spaces
      *> rules: [SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
      *>    2002-SR-12.2.6.2-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_currency_string_with_symbol
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR23a: "shall contain at least one nonspace
      *> character"
      *> The currency string is two spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WOYPPSM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "  " PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
