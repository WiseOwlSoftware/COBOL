      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-8
      *> rules: [2002-GR-13.16.38.3-8, 2014-GR-13.18.40.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR8 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1935 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(3)X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
