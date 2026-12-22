      *>--- conformance-case
      *> id: 2014-SR-13_18_43_2-5
      *> rules: [2014-SR-13.18.43.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.43.2 SR5 (RECORD clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2922 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20
           DEPENDING ON W.
       01 F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 W.
          05 W1 PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
