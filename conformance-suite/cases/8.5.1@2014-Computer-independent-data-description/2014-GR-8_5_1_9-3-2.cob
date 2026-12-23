      *>--- conformance-case
      *> id: 2014-GR-8_5_1_9-3-2
      *> rules: [2014-GR-8.5.1.9-3, 2014-SR-14.9.24.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.9 GR3 (Computer independent data description). A
      *> refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1931 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r7 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11SO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GA.
           05 DA PIC X(3).
           05 DD PIC X DYNAMIC LENGTH.
           05 DB PIC X(2).
       01 GB.
           05 FA PIC X(3).
           05 FB PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE GA TO GB.
           DISPLAY "DONE".
           STOP RUN.
