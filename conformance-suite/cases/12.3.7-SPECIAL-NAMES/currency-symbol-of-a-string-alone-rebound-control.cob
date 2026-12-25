      *>--- conformance-case
      *> id: currency-symbol-of-a-string-alone-rebound-control
      *> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of currency-symbol-of-a-string-alone-rebound:
      *> the symbols are U and W. Each gives its own currency
      *> string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "U"
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "W".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC U9.
       01  E2 PIC W9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E1
           MOVE 6 TO E2
           DISPLAY E1 " " E2
           STOP RUN.
