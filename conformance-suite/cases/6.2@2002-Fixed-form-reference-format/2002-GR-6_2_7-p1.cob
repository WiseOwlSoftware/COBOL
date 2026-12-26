      *>--- conformance-case
      *> id: 2002-GR-6_2_7-p1
      *> rules: [2002-GR-6.2.7-p1, 2002-GR-6.1.2-T1.4, 2002-GR-6.2.7-p3,
      *>    2002-GR-7-p7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:6.2.7 p1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DBGTEST.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
000600 PROCEDURE DIVISION.
000700     DISPLAY "START".
000800D    DISPLAY "FIXED".
000900     >>D DISPLAY "FLOATING".
001000     DISPLAY "END".
001100     STOP RUN.
