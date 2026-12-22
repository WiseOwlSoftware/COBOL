      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-3
      *> rules: [2014-SR-13.18.44.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR3 (REDEFINES clause). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2739 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 SR PIC X(4).
       01 SR2 REDEFINES SR PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
