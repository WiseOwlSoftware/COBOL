      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_4
      *> rules: [2002-RV-15.47-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 4 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9.
       01 WS-B PIC 9.
       01 WS-C PIC 9.
       01 WS-D PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION MOD(FUNCTION MAX(3 7 5) 4) TO WS-A
           MOVE FUNCTION MOD(FUNCTION RANGE(2 10 5) 3) TO WS-B
           MOVE FUNCTION MOD(FUNCTION MIN(9 4 6) 3) TO WS-C
           MOVE FUNCTION MAX(12 3 45) TO WS-D
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY WS-C
           DISPLAY WS-D
           STOP RUN.
