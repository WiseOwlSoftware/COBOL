      *>--- conformance-case
      *> id: 2002-RV-15_54-p2
      *> rules: [2002-RV-15.54-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.54 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N    PIC S9(5)V99 VALUE ZERO.
       01 WS-E1   PIC -(5)9.99.
       01 WS-E2   PIC 9(4).99.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION NUMVAL(" -123.45 ")
           MOVE WS-N TO WS-E1
           DISPLAY "[" WS-E1 "]"
           COMPUTE WS-N = FUNCTION NUMVAL("12.5") + 1
           MOVE WS-N TO WS-E2
           DISPLAY WS-E2
           IF FUNCTION NUMVAL("7") * 2 = 14
               DISPLAY "NUMERIC OK"
           ELSE
               DISPLAY "NUMERIC BAD"
           END-IF
           STOP RUN.
