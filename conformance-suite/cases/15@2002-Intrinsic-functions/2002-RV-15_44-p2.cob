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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A     PIC 99V99.
       01 WS-E     PIC 99.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-A = FUNCTION MEDIAN (1 3 2 4) + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A = FUNCTION MIDRANGE (1 4) + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A = FUNCTION MEAN (1 2 3 4) + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A = FUNCTION FRACTION-PART (3.75) * 4
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           COMPUTE WS-A = FUNCTION NUMVAL ("12.5") + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           STOP RUN.
