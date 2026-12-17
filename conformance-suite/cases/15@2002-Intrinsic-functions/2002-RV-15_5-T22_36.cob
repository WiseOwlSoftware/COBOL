      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_36
      *> rules: [2002-RV-15.5-T22.36]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 36 (Intrinsic functions). A refusal:
      *> the rule forbids line 7 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1627 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LDTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-D PIC X(40).
000600 PROCEDURE DIVISION.
000700     MOVE FUNCTION LOCALE-DATE(20020101) TO WS-D.
000800     DISPLAY WS-D.
000900     STOP RUN.
