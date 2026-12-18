      *>--- conformance-case
      *> id: 2002-GR-6_2_2-p1
      *> rules: [2002-GR-6.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.2 p1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INDTEST.
000300 PROCEDURE DIVISION.
000400*    DISPLAY "COMMENT LINE".
000500     DISPLAY "LINE 1".
000600/    DISPLAY "PAGE EJECT COMMENT".
000700     DISPLAY "LINE 2".
000800*    STOP RUN.
000900     DISPLAY "LINE 3".
001000     STOP RUN.
