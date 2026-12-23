      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_5-p1
      *> rules: [2002-GR-8.3.1.1.1.5-p1, 2014-GR-8.3.1.1.1.4-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.5 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CVNTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-X PIC X(10) VALUE SPACES.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800       >>DEFINE MYVAR AS 5
000900       >>IF MYVAR = 5
001000     MOVE "FIVE" TO WS-X
001100       >>ELSE
001200     MOVE "OTHER" TO WS-X
001300       >>END-IF
001400     DISPLAY WS-X
001500       >>IF MYVAR > 7
001600     DISPLAY "GREATER"
001700       >>ELSE
001800     DISPLAY "NOT GREATER"
001900       >>END-IF
002000     STOP RUN.
