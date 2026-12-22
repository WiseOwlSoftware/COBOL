      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-2-3
      *> rules: [2014-SR-12.4.4.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.2 SR2 (File control entry). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2634 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s021f.dat".
           SELECT F ASSIGN TO "s021f2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE "A" TO R.
       END FUNCTION S021FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M4.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M4.
