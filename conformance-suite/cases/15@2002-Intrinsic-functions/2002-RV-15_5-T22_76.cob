      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_76
      *> rules: [2002-RV-15.5-T22.76]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 76 (Intrinsic functions). A refusal:
      *> the rule forbids line 7 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1627 there; a compiler that
      *> accepts it fails. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Y2YTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-YEAR PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION YEAR-TO-YYYY ("05", 50, 1995) TO WS-YEAR
           DISPLAY WS-YEAR
           STOP RUN.
