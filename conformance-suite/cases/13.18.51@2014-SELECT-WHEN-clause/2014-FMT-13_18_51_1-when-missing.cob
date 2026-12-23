      *>--- conformance-case
      *> id: 2014-FMT-13_18_51_1-when-missing
      *> rules: [2014-FMT-13.18.51.1]
      *> requires: [A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.1. A refusal: SELECT is written without the key
      *> word WHEN. Its conforming twin is
      *> 2014-FMT-13_18_51_1-when-missing-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "selwhen.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 SELECT IS-A.
         02 T PIC X.
           88 IS-A VALUE "A".
       01 R2 SELECT WHEN OTHER.
         02 U PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
