      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-10
      *> rules: [2002-SR-13.16.36.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR10 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SCROCC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-COUNT PIC 9 VALUE 3.
000600 SCREEN SECTION.
000700 01 S1.
000800    05 S-ROW OCCURS 3 TIMES.
000900       10 LINE PLUS 1 COLUMN 1 VALUE "ROW".
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     DISPLAY "SCREEN OCCURS OK"
001300     DISPLAY WS-COUNT
001400     STOP RUN.
