      *>--- conformance-case
      *> id: 2002-SR-6_1_2_1-8-legal
      *> rules: [2002-SR-6.1.2.1-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR8 (Floating indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> form SR8 permits is used: '>>D' sits on a line with no fixed
      *> debugging or continuation indicator. But line 5 names its own
      *> computer-name MYCOMP, breaking portability; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLOATDBG.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     DISPLAY "BEFORE"
000900     >>D DISPLAY "DEBUG"
001000     DISPLAY "AFTER"
001100     STOP RUN.
