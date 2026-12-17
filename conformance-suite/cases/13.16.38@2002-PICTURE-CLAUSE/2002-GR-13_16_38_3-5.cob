      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-5
      *> rules: [2002-GR-13.16.38.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR5 (PICTURE clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-NUM        PIC 9(4) VALUE 1234.
       01  W-ALPHA      PIC A(4).
       PROCEDURE DIVISION.
           MOVE W-NUM TO W-ALPHA.
           DISPLAY W-ALPHA.
           STOP RUN.
