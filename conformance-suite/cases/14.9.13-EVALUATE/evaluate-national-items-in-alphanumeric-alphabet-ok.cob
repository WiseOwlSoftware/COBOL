      *>--- conformance-case
      *> id: evaluate-national-items-in-alphanumeric-alphabet-ok
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> evaluate-national-items-in-alphanumeric-alphabet: the alphabet
      *> is a national one. It runs C, B, A, so B is in the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVNIAAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-N FOR NATIONAL IS N"C" N"B" N"A"
           ALPHABET REV-A IS "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC N VALUE N"B".
       01 LO PIC N VALUE N"C".
       01 HI PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE N WHEN LO THRU HI IN REV-N DISPLAY "IN"
               WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
