      *>--- conformance-case
      *> id: 2002-RV-15_77-p2
      *> rules: [2002-RV-15.77-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.77 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(5) VALUE "ABCDE".
       01 WS-N PIC 9(3) VALUE ZERO.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY WS-S(FUNCTION TEST-DAY-YYYYDDD(2004367):1)
           COMPUTE WS-N = FUNCTION TEST-DAY-YYYYDDD(2004060)
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
