      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-9
      *> rules: [2002-SR-14.8.4.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR9 (CALL statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1632 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING FUNCTION NUMVAL("1")
           DISPLAY RES
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
