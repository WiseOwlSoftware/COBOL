      *>--- conformance-case
      *> id: c13r-picture-currency-legal
      *> rules: [2002-SR-13.16.38.2-25, 2014-SR-13.18.40.2-26,
      *>     SR-13.18.40.3-28]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The nearest legal form of the floating currency symbol rule
      *> whose violation is the flagged test
      *> c13r-picture-two-currency-floating-flagged: that test is this
      *> program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RCUL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC UUU9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
