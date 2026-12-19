      *>--- conformance-case
      *> id: 2002-RV-15_59-p2
      *> rules: [2002-RV-15.59-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.59 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       01 N PIC 9(3).
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX(3 9 4) TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FUNCTION ORD-MIN(3 9 1) TO N
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FUNCTION SIGN(-5) + 2
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY W(FUNCTION ORD-MAX(1 5 2):FUNCTION SIGN(7))
           DISPLAY W(FUNCTION ORD-MIN(4 3 9):FUNCTION ORD-MAX(1 9))
           STOP RUN.
