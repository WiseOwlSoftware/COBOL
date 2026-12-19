      *>--- conformance-case
      *> id: 2002-SR-6_2-p1
      *> rules: [2002-SR-6.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p1 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> Figure 1: sequence number 1-6, indicator area 7, program-text
      *> area from 8 to margin R; '*' in the indicator area makes a
      *> comment line, discarded (6.4 GR2); what the text leaves to the
      *> implementor, which this test does not show: 6.2 p5: 'The
      *> rightmost character position of the program-text area is a
      *> fixed position defined by the implementor.' Whether "BAD" in
      *> column 73 is ignored or is program text, a syntax error, is
      *> left open; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REFFMT.
000300 PROCEDURE DIVISION.
000400*    DISPLAY "COMMENT"
000500     DISPLAY "OK"
000600     DISPLAY "DONE"
000700     STOP RUN.
