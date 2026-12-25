      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1_2-6
      *> rules: [2002-SR-8.4.1.1.2-6, 2014-SR-8.4.1.1.2-8,
      *>    SR-8.4.2.2.3-8]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_1_1_2-6-control
      *>---
      *> §2002:8.4.1.1.2 SR6 (Qualification). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5997 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1OUT".
           SELECT F2 ASSIGN TO "F2OUT".
       DATA DIVISION.
       FILE SECTION.
       FD F1 LINAGE IS 10 LINES.
       01 R1 PIC X(10).
       FD F2 LINAGE IS 20 LINES.
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2
<<         MOVE LINAGE-COUNTER TO N
           CLOSE F1 F2
           STOP RUN.
