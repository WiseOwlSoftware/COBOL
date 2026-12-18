      *>--- conformance-case
      *> id: 2002-AR-15_2-p2-legal
      *> rules: [2002-AR-15.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGTYP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "abc".
       01 WS-N PIC 9(3) VALUE 17.
       01 WS-R PIC 9(3).
       PROCEDURE DIVISION.
           DISPLAY FUNCTION REVERSE(WS-A)
           COMPUTE WS-R = FUNCTION MOD(WS-N, 5)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION MIN(WS-N, 9, 12)
           DISPLAY WS-R
           STOP RUN.
