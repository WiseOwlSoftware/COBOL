      *>--- conformance-case
      *> id: 2014-SR-12_4_4_11_2-1
      *> rules: [2014-SR-12.4.4.11.2-1, 2014-SR-12.4.4.5.2-1]
      *> flag: {kind: syntax, at: [2014]}
      *> control: 2014-SR-12_4_4_11_2-1-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.11.2 SR1 (RECORD KEY clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2024 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D11A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D11A.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
<<             RECORD KEY IS K(1)
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 T OCCURS 2.
              10 K PIC X(3).
           05 D PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
