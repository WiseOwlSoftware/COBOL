      *>--- conformance-case
      *> id: 2002-RV-15_57-p2
      *> rules: [2002-RV-15.57-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.57 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCDE".
       01 N PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY S(FUNCTION ORD-MAX(3 9 2):1)
           DISPLAY S(FUNCTION ORD-MIN(3 9 2):1)
           COMPUTE N = FUNCTION FACTORIAL(FUNCTION MOD(11 4))
           DISPLAY N
           DISPLAY S(FUNCTION INTEGER(4.7):1)
           DISPLAY S(FUNCTION LENGTH(S):1)
           COMPUTE N = FUNCTION FACTORIAL(FUNCTION ORD-MAX(1 5 4))
           DISPLAY N
           STOP RUN.
