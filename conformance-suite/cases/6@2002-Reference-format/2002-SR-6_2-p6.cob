      *>--- conformance-case
      *> id: 2002-SR-6_2-p6
      *> rules: [2002-SR-6.2-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p6 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SEQTST.
000300 PROCEDURE DIVISION.
000400*    DISPLAY "COMMENT LINE".
000500     DISPLAY "LINE 1".
00060*     DISPLAY "LINE 2".
ABCDE*     DISPLAY "LINE 3".
*****D     DISPLAY "LINE 4".
000900     STOP RUN.
