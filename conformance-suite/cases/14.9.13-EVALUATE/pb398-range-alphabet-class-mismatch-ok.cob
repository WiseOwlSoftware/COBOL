      *>--- conformance-case
      *> id: pb398-range-alphabet-class-mismatch-ok
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb398-range-alphabet-class-mismatch:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG5-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NB PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-NB WHEN "A" THRU "C" IN AL DISPLAY "IN"
               WHEN OTHER                DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
