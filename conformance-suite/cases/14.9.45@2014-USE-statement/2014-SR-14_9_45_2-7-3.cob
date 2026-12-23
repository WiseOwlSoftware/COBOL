      *>--- conformance-case
      *> id: 2014-SR-14_9_45_2-7-3
      *> rules: [2014-SR-14.9.45.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.2 SR7 (USE statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0897 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "nofile-1.dat" FILE STATUS IS S1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       DP1.
           CONTINUE.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       DP2.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT F1
           DISPLAY "S=" S1
           STOP RUN.
