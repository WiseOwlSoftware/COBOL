      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-31-unknown-sequence
      *> rules: [2014-SR-13.18.63.2-31]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4331C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS LOCALE LC
           LOCALE LC IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "C".
          88 VALUES "M" THRU "B" IN AL VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" X "]"
           STOP RUN.
