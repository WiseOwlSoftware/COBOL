      *>--- conformance-case
      *> id: 2014-RV-15_30_2-1
      *> rules: [2014-RV-15.30.2-1, 2014-FMT-15.30.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.30.2 RV1 (EXCEPTION-STATUS function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWEC.
       PROCEDURE DIVISION.
       MAIN-P.
           raise exception ec-user-lo.
           DISPLAY "S=[" FUNCTION EXCEPTION-STATUS "]".
           STOP RUN.
