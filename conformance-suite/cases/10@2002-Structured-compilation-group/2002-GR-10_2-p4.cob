      *>--- conformance-case
      *> id: 2002-GR-10_2-p4
      *> rules: [2002-GR-10.2-p4, 2014-GR-10.3-p4, 2014-GR-10.3-p1,
      *>    2002-GR-10.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:10.2 p4 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAIN1.
000300 PROCEDURE DIVISION.
000400     DISPLAY "ONE".
000500     CALL "SUB2".
000600     DISPLAY "THREE".
000700     STOP RUN.
000800 END PROGRAM MAIN1.
000900 IDENTIFICATION DIVISION.
001000 PROGRAM-ID. SUB2.
001100 PROCEDURE DIVISION.
001200     DISPLAY "TWO".
001300     GOBACK.
001400 END PROGRAM SUB2.
