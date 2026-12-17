      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_37
      *> rules: [2002-RV-15.5-T22.37]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 37 (Intrinsic functions). A refusal:
      *> the rule forbids line 7 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1627 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME(120000) TO WS-T
           DISPLAY WS-T
           STOP RUN.
