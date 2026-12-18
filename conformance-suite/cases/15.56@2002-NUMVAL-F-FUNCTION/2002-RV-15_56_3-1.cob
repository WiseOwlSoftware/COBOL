      *>--- conformance-case
      *> id: 2002-RV-15_56_3-1
      *> rules: [2002-RV-15.56.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.56.3 RV1 (NUMVAL-F function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(14) VALUE "  -  1.5E+2   ".
       01  WS-B    PIC X(14) VALUE " +   12.5E-1  ".
       01  WS-R    PIC -9(5).99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION NUMVAL-F (WS-A)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION NUMVAL-F (WS-B)
           DISPLAY WS-R
           STOP RUN.
