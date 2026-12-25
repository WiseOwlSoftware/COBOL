      *>--- conformance-case
      *> id: 2014-SR-12_4_4_11_2-3
      *> rules: [2014-SR-12.4.4.11.2-3, SR-12.4.5.12.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-12_4_4_11_2-3-control
      *> requires: [A.3-40, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.11.2 SR3 (RECORD KEY clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0863 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D13A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D13A.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
<<             RECORD KEY IS PK SOURCE IS K1 K2
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K1 PIC X(3).
           05 K2 PIC X DYNAMIC LENGTH.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
