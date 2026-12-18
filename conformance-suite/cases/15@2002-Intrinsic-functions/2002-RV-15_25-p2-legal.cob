      *>--- conformance-case
      *> id: 2002-RV-15_25-p2-legal
      *> rules: [2002-RV-15.25-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.25 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1525.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE ALL "*".
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-STATEMENT TO W
           DISPLAY "[" W "]"
           IF FUNCTION EXCEPTION-STATEMENT = SPACES
               DISPLAY "SP"
           ELSE
               DISPLAY "NS"
           END-IF
           STOP RUN.
