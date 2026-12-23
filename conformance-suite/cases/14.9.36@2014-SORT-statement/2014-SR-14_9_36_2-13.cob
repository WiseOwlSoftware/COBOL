      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-13
      *> rules: [2014-SR-14.9.36.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.2 SR13 (SORT statement). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR13A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT U ASSIGN TO "U.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD U.
       01 UR PIC X.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           SORT WS-X ASCENDING
           STOP RUN.
