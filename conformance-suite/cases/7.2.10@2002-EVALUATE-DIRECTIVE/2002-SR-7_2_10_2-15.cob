      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-15
      *> rules: [2002-SR-7.2.10.2-15, 2014-SR-7.3.10.2-15,
      *>    2014-SR-7.3.6-p1, 2002-SR-7.2.6-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.10.2 SR15 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Format 2 is '>>EVALUATE TRUE' only. FALSE is no compile-time
      *> boolean expression (7.2.6), so '>>EVALUATE FALSE' is not 2002;
      *> nor does the test use a boolean-expression; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>EVALUATE B"1100" B-AND B"1010"
       >>WHEN B"1000"
           DISPLAY "AND OK"
       >>WHEN OTHER
           DISPLAY "AND BAD"
       >>END-EVALUATE
       >>EVALUATE B"10" B-OR B"01"
       >>WHEN B"10"
           DISPLAY "OR BAD"
       >>WHEN B"11"
           DISPLAY "OR OK"
       >>END-EVALUATE
       >>EVALUATE B"01"
       >>WHEN B-NOT B"10"
           DISPLAY "NOT OK"
       >>WHEN OTHER
           DISPLAY "NOT BAD"
       >>END-EVALUATE
           STOP RUN.
