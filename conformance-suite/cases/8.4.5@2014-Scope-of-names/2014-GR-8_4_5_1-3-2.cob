      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1-3-2
      *> rules: [2014-GR-8.4.5.1-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.5.1 GR3 (Scope of names). A refusal: the rule forbids
      *> line 18 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1639 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11OA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "S11IB".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11IB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 X PIC X(5) VALUE "ONE".
       01 G2.
           05 X PIC X(5) VALUE "TWO".
       PROCEDURE DIVISION.
           DISPLAY X.
           EXIT PROGRAM.
       END PROGRAM S11IB.
       END PROGRAM S11OA.
