      *>--- conformance-case
      *> id: 2002-RV-15_72-p2
      *> rules: [2002-RV-15.72-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.72 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * VARIANCE IS A NUMERIC FUNCTION USED IN ARITHMETIC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9V99.
       01 WS-B PIC 99V99.
       01 WS-EA PIC 9.99.
       01 WS-EB PIC 99.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-A = FUNCTION VARIANCE(2 4 4 4 5 5 7 9)
           MOVE WS-A TO WS-EA
           DISPLAY WS-EA
           COMPUTE WS-B = FUNCTION VARIANCE(1 2 3 4 5) * 3 + 0.5
           MOVE WS-B TO WS-EB
           DISPLAY WS-EB
           IF FUNCTION VARIANCE(1 2 3 4 5) = 2
               DISPLAY "NUMERIC OK"
           ELSE
               DISPLAY "NUMERIC BAD"
           END-IF
           STOP RUN.
