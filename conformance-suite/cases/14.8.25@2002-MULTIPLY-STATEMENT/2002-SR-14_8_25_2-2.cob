      *>--- conformance-case
      *> id: 2002-SR-14_8_25_2-2
      *> rules: [2002-SR-14.8.25.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.25.2 SR2 (MULTIPLY statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1675 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULTREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC 9(2) VALUE 3.
       01 B-ITEM PIC 9(2) VALUE 4.
       01 C-NUM PIC 9(4) VALUE 0.
       01 C-ALPHA PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
           MULTIPLY A-ITEM BY B-ITEM GIVING C-ALPHA.
           DISPLAY C-NUM.
           STOP RUN.
