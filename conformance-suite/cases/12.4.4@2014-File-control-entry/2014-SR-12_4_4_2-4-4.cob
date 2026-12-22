      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-4-4
      *> rules: [2014-SR-12.4.4.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.2 SR4 (File control entry). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2645 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L44.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO N"s021.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
