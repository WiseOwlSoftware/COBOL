      *>--- conformance-case
      *> id: pb1920-currency-string-refused-symbol-stands-control
      *> rules: [SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
      *>    2002-SR-12.2.6.2-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1920-currency-string-refused-symbol-stands:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1920CSK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC #9.99.
       PROCEDURE DIVISION.
           MOVE 1.5 TO A
           DISPLAY A
           STOP RUN.
