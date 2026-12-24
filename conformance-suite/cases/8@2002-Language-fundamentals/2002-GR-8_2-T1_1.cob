      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_1
      *> rules: [2002-GR-8.2-T1.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 Table 1 row 1 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: 8.2: LC_COLLATE | Collating sequence; SET
      *> specifying USER-DEFAULT sets the current runtime locale for the
      *> specified locale categories to the user default locale; what
      *> the text leaves to the implementor, which this test does not
      *> show: 8.2 p6: 'The implementor shall specify the manner in
      *> which the user default locale is defined'. Which locale, and so
      *> which collating sequence LC_COLLATE yields, is left open. Only
      *> acceptance of SET LOCALE LC_COLLATE is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           DISPLAY "LC-COLLATE-SET"
           STOP RUN.
