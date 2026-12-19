      *>--- conformance-case
      *> id: 2002-RV-15_44-p2
      *> rules: [2002-RV-15.44-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.44 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: 15.44
      *> is LOG10 (15.43 LOG, 15.44 LOG10): 'The type of this function
      *> is numeric.' The test never references LOG10; MEDIAN, MIDRANGE,
      *> MEAN, FRACTION-PART and NUMVAL decide its output; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A     PIC S99V99 VALUE ZERO.
       01 WS-E     PIC -99.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-A ROUNDED = FUNCTION LOG10 (1000) + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A ROUNDED = FUNCTION LOG10 (0.01) * 3
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A ROUNDED = FUNCTION LOG10 (100) / 4
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           STOP RUN.
