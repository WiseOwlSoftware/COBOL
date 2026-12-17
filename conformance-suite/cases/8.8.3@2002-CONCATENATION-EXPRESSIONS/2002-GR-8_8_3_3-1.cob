      *>--- conformance-case
      *> id: 2002-GR-8_8_3_3-1
      *> rules: [2002-GR-8.8.3.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.3.3 GR1 (Concatenation expressions). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1657 there; a compiler that accepts it
      *> fails. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE "1" & ZERO.
       PROCEDURE DIVISION.
           DISPLAY WS-N
           STOP RUN.
