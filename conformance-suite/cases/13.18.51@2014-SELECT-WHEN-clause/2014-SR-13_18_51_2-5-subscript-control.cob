      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-5-subscript-control
      *> rules: [2014-SR-13.18.51.2-5, 2014-FMT-13.18.51.1]
      *> accept: [2014]
      *> requires: [2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.2 SR5. The conforming twin of
      *> 2014-SR-13_18_51_2-5-subscript: IS-A (1) names the
      *> first elementary data item of the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "selsub.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING 1 TO 9
           FORMAT CHARACTER DATA.
       01 R1 SELECT WHEN IS-A (1).
         02 T PIC X OCCURS 2.
           88 IS-A VALUE "A".
       01 R2 SELECT WHEN OTHER.
         02 U PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
