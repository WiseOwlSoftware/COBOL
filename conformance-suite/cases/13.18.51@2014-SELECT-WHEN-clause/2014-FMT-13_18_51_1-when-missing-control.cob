      *>--- conformance-case
      *> id: 2014-FMT-13_18_51_1-when-missing-control
      *> rules: [2014-FMT-13.18.51.1]
      *> accept: [2014]
      *> requires: [2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.1. The conforming twin of
      *> 2014-FMT-13_18_51_1-when-missing: SELECT WHEN condition-name
      *> and SELECT WHEN OTHER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "selwhen.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 SELECT WHEN IS-A.
         02 T PIC X.
           88 IS-A VALUE "A".
       01 R2 SELECT WHEN OTHER.
         02 U PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
