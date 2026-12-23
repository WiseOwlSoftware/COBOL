      *>--- conformance-case
      *> id: 2002-AR-15_47_2-1
      *> rules: [2002-AR-15.47.2-1, 2014-AR-15.55.2-1, AR-15.59.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47.2 AR1 (MAX function). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1627 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAXB.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 B PIC 1(4) VALUE B"1010".
000600 01 N PIC 9 VALUE 7.
000700 PROCEDURE DIVISION.
000800     DISPLAY FUNCTION MAX(B)
000900     STOP RUN.
