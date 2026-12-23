      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1-8
      *> rules: [2014-FMT-13.4.4.1, 2014-FMT-13.18.24.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.1 (File description entry). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2104 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF048.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 RECORD IS VARYING IN SIZE FROM 1 TO 60 CHARACTERS
           FORMAT BIT BIT DATA.
       01 R1.
           05 RB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
