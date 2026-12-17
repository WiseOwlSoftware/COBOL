      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_15
      *> rules: [2002-RV-15.5-T22.15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 15 (Intrinsic functions). A refusal:
      *> the rule forbids line 7 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1627 there; a compiler that
      *> accepts it fails. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYTOY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC 9(7).
       PROCEDURE DIVISION.
           MOVE FUNCTION DAY-TO-YYYYDDD ("85001" 50 2000) TO WS-RESULT
           DISPLAY WS-RESULT
           STOP RUN.
