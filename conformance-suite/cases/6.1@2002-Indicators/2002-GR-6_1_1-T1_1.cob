      *>--- conformance-case
      *> id: 2002-GR-6_1_1-T1_1
      *> rules: [2002-GR-6.1.1-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.1 Table 1 row 1 (Indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTIND.
000300 PROCEDURE DIVISION.
000400     DISPLAY "LINE 1".
000500*    DISPLAY "COMMENTED".
000600*MAIN-PARA. DISPLAY "ALSO COMMENTED".
000700     DISPLAY "LINE 2".
000800     STOP RUN.
