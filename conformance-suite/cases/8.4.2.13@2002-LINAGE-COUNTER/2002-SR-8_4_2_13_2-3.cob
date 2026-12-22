      *>--- conformance-case
      *> id: 2002-SR-8_4_2_13_2-3
      *> rules: [2002-SR-8.4.2.13.2-3, 2014-SR-8.4.2.14.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.13.2 SR3 (LINAGE-COUNTER). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5997 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LCQ1.TXT".
           SELECT F2 ASSIGN TO "LCQ2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LINAGE IS 10 LINES.
       01  R1 PIC X(10).
       FD  F2
           LINAGE IS 20 LINES.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  W1 PIC 9.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2.
           MOVE LINAGE-COUNTER TO W1.
           DISPLAY W1.
           CLOSE F1 F2.
           STOP RUN.
