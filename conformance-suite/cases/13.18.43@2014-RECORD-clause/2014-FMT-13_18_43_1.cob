      *>--- conformance-case
      *> id: 2014-FMT-13_18_43_1
      *> rules: [2014-FMT-13.18.43.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.43.1 (RECORD clause). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1970 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "recorder.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD VARYING DEPENDING ON N FROM 1 TO 10.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
