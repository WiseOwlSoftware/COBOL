      *>--- conformance-case
      *> id: pb843-range-identifier-alphabet-numeric-ok
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb843-range-identifier-alphabet-numeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB843NEG2-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N  PIC X VALUE "E".
       01 WS-LO PIC X VALUE "A".
       01 WS-HI PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-N WHEN WS-LO THRU WS-HI IN AL DISPLAY "IN"
               WHEN OTHER                  DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
