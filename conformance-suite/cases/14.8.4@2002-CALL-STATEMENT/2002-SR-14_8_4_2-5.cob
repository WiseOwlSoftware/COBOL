      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-5
      *> rules: [2002-SR-14.8.4.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR5 (CALL statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "aaaaa".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE FUNCTION UPPER-CASE(WS-X)
           DISPLAY WS-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(5).
       PROCEDURE DIVISION USING LK-X.
           MOVE "BBBBB" TO LK-X
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
