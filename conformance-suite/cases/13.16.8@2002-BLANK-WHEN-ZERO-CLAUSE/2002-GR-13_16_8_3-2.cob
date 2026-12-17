      *>--- conformance-case
      *> id: 2002-GR-13_16_8_3-2
      *> rules: [2002-GR-13.16.8.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.8.3 GR2 (BLANK WHEN ZERO clause). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL0844 there; a compiler that accepts it
      *> fails. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM PIC 9(3) BLANK WHEN ZERO.
       01  WS-N    PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
           ADD WS-ITEM TO WS-N
           DISPLAY WS-N
           STOP RUN.
