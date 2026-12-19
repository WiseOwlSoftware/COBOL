      *>--- conformance-case
      *> id: 2002-RV-15_8-p2
      *> rules: [2002-RV-15.8-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.8 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Every expected line is a DISPLAY of an unedited numeric item
      *> (PIC 9(3)), whose device form the implementor defines; the
      *> program breaks the suite's portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9V99 VALUE 0.
       01 WS-E PIC 9.99.
       01 WS-H PIC 9(3) VALUE 0.
       01 WS-F PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-R ROUNDED = FUNCTION ANNUITY (0 4)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-R ROUNDED = FUNCTION ANNUITY (0 2)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-H ROUNDED = FUNCTION ANNUITY (0 4) * 100
           MOVE WS-H TO WS-F
           DISPLAY WS-F
           STOP RUN.
