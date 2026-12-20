      *>--- conformance-case
      *> id: 2002-RV-15_81-p1
      *> rules: [2002-RV-15.81-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.81 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Y2YTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-YEAR PIC 9(4).
       01  WS-YEAR-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION YEAR-TO-YYYY (45 50 2000) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           MOVE FUNCTION YEAR-TO-YYYY (60 50 2000) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           MOVE FUNCTION YEAR-TO-YYYY (50 50 2000) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           MOVE FUNCTION YEAR-TO-YYYY (51 50 2000) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           STOP RUN.
