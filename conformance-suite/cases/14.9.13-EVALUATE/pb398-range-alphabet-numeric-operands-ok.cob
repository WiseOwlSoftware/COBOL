      *>--- conformance-case
      *> id: pb398-range-alphabet-numeric-operands-ok
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb398-range-alphabet-numeric-operands: the same
      *> range of numeric literals without an alphabet-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG3C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-N WHEN 1 THRU 9 DISPLAY "IN"
               WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
