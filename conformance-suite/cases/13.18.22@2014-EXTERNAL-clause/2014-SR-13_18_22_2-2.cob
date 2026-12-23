      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-2
      *> rules: [2014-SR-13.18.22.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.22.2 SR2 (EXTERNAL clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2159 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UQFDFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a.dat".
           SELECT H ASSIGN TO "a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL AS "ONE".
       01 FR PIC X.
       FD H IS EXTERNAL AS "ONE".
       01 HR PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
