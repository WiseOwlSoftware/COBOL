      *>--- conformance-case
      *> id: 2002-RV-15_55-p1
      *> rules: [2002-RV-15.55-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N    PIC 9(5)V99.
       01 WS-E    PIC 9(4).99.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION NUMVAL-C("$1,234.56")
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           COMPUTE WS-N = FUNCTION NUMVAL-C("EUR12.50", "EUR")
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
