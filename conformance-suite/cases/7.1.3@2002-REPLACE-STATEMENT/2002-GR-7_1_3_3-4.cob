      *>--- conformance-case
      *> id: 2002-GR-7_1_3_3-4
      *> rules: [2002-GR-7.1.3.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.3 GR4 (REPLACE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPSTK.
       PROCEDURE DIVISION.
       REPLACE ==AAA== BY =="FIRST"==.
       REPLACE ALSO ==BBB== BY =="SECOND"==.
           DISPLAY BBB.
       REPLACE LAST OFF.
           DISPLAY AAA.
           STOP RUN.
