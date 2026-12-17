      *>--- conformance-case
      *> id: 2002-GR-7_1_3_3-5
      *> rules: [2002-GR-7.1.3.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.3 GR5 (REPLACE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       PROCEDURE DIVISION.
           REPLACE =="AAA"== BY =="BBB"==.
           DISPLAY "AAA".
           DISPLAY "AAA".
           REPLACE OFF.
           DISPLAY "AAA".
           STOP RUN.
