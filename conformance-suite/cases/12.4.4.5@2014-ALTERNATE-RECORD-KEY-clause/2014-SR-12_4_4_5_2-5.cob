      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-5
      *> rules: [2014-SR-12.4.4.5.2-5, SR-12.4.5.6.3-5,
      *>    2002-SR-12.3.4.5.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_5_2-5-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.5.2 SR5 (ALTERNATE RECORD KEY clause). A refusal:
      *> the rule forbids line 10 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL0863 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r9 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A5D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a5d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             ALTERNATE RECORD KEY IS AK SOURCE IS B C
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 6 TO 12 CHARACTERS.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
          05 C PIC X(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
