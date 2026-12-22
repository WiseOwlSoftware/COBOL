      *>--- conformance-case
      *> id: suite02-currency-sign-n-control
      *> rules: [2002-SR-12.2.6.2-19, 2014-SR-12.3.6.2-22]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of suite02-currency-sign-n-flagged: the program
      *> with another character as the currency sign. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2CCN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
