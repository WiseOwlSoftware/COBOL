      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_5
      *> rules: [2002-SR-13.16.38.5-T12.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 5 (PICTURE clause). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1935 there; a compiler that
      *> accepts it fails. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICZROW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC 9ZZ.
       PROCEDURE DIVISION.
           MOVE 5 TO E1
           DISPLAY "[" E1 "]"
           STOP RUN.
