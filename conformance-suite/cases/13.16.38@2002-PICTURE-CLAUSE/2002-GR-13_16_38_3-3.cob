      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-3
      *> rules: [2002-GR-13.16.38.3-3, 2014-GR-13.18.40.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR3 (PICTURE clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1675 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) BLANK WHEN ZERO.
       01 Y PIC 9(3).
       PROCEDURE DIVISION.
           MOVE 0 TO X
           ADD 1 TO X
           DISPLAY X
           STOP RUN.
