      *>--- conformance-case
      *> id: c13r-picture-currency-editing-legal
      *> rules: [SR-13.18.40.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The nearest legal form of the EDITING rule about currency
      *> letters whose violation is the flagged test
      *> c13r-picture-editing-currency-letter-flagged: that test is this
      *> program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RCEL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C2 PIC 9999T EDITING T IS ":".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
