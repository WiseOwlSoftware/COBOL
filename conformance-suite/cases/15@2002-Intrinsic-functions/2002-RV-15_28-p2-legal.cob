      *>--- conformance-case
      *> id: 2002-RV-15_28-p2-legal
      *> rules: [2002-RV-15.28-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.28 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S    PIC X(31).
       01 W-T    PIC X(31).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-STATUS TO W-S
           MOVE FUNCTION EXCEPTION-STATEMENT TO W-T
           DISPLAY "[" W-S(1:3) "]"
           DISPLAY "[" W-T(1:3) "]"
           IF W-S = SPACES AND W-T = SPACES
              DISPLAY "ALNUM-OK"
           ELSE
              DISPLAY "ALNUM-BAD"
           END-IF
           STOP RUN.
