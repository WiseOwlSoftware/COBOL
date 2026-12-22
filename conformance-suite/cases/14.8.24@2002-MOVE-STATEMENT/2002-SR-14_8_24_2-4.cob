      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-4
      *> rules: [2002-SR-14.8.24.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR4 (MOVE statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1632 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVRCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "xyz".
       PROCEDURE DIVISION.
           MOVE "ABC" TO FUNCTION UPPER-CASE(WS-A).
           DISPLAY WS-A.
           STOP RUN.
