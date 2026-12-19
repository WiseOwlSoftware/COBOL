      *>--- conformance-case
      *> id: 2002-RV-15_29-p2
      *> rules: [2002-RV-15.29-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.29 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Type
      *> of EXP is numeric, so it may appear in COMPUTE and in a numeric
      *> comparison. But the test DISPLAYs WS-SUM, an unedited numeric
      *> item, which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SUM        PIC 9.
       01  WS-ED         PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-SUM ROUNDED = FUNCTION EXP (0) + 1
           MOVE WS-SUM TO WS-ED
           DISPLAY WS-ED
           IF FUNCTION EXP (1) > 2
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
