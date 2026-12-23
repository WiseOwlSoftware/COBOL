      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-5-subscript
      *> rules: [2014-SR-13.18.51.2-5, 2014-FMT-13.18.51.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.2 SR5. With a FORMAT clause the conditional
      *> variable shall be the first elementary data item of the record;
      *> IS-A (2) names the second occurrence of T, so it is refused.
      *> Its conforming twin is
      *>   2014-SR-13_18_51_2-5-subscript-control.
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
       01 R1 SELECT WHEN IS-A (2).
         02 T PIC X OCCURS 2.
           88 IS-A VALUE "A".
       01 R2 SELECT WHEN OTHER.
         02 U PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
