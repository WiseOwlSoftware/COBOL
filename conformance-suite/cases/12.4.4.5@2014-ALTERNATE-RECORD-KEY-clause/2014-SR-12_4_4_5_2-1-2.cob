      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-1-2
      *> rules: [2014-SR-12.4.4.5.2-1, 2014-SR-12.4.4.11.2-1]
      *> flag: {kind: syntax, at: [2014]}
      *> control: 2014-SR-12_4_4_5_2-1-2-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.5.2 SR1 (ALTERNATE RECORD KEY clause). A refusal:
      *> the rule forbids line 10 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL2024 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r9 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1D2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a1d2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             ALTERNATE RECORD KEY IS AK SOURCE IS K A(2)
                   WITH DUPLICATES
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 T OCCURS 2.
             10 A PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
