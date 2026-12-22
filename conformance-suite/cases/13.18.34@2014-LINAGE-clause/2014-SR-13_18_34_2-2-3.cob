      *>--- conformance-case
      *> id: 2014-SR-13_18_34_2-2-3
      *> rules: [2014-SR-13.18.34.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.34.2 SR2 (LINAGE clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2025 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LS2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "lin.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 9 LINES
           LINES AT BOTTOM W.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  W.
           02  W1 PIC 99 VALUE 1.
       PROCEDURE DIVISION.
           OPEN OUTPUT LPF
           CLOSE LPF
           STOP RUN.
