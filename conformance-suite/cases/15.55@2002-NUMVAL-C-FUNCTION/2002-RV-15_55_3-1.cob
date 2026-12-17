      *>--- conformance-case
      *> id: 2002-RV-15_55_3-1
      *> rules: [2002-RV-15.55.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.3 RV1 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4).99.
       01 WS-B PIC -99.99.
       PROCEDURE DIVISION.
           COMPUTE WS-A = FUNCTION NUMVAL-C("$1,234.56")
           COMPUTE WS-B = FUNCTION NUMVAL-C(" $12.50 CR ")
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
