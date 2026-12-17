      *>--- conformance-case
      *> id: 2002-FMT-15_39_1
      *> rules: [2002-FMT-15.39.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.39.1 (LENGTH function). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1504 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LENTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(5).
000600 01 WS-N PIC 9(3).
000700 PROCEDURE DIVISION.
000800     COMPUTE WS-N = FUNCTION LENGTH ( WS-A WS-A )
000900     DISPLAY WS-N
001000     STOP RUN.
