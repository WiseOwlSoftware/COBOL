      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1-6
      *> rules: [2014-FMT-13.4.4.1, 2014-SR-13.4.4.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.1 (File description entry). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2604 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF046.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F1 RECORD IS VARYING IN SIZE FROM 1 TO 60 CHARACTERS
           FORMAT CHARACTER DATA.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
