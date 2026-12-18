      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p4
      *> rules: [2002-RV-15.3.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p4 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Under native arithmetic, what precision and
      *> representation does the implementor give a non-integer
      *> intrinsic result, e.g. FUNCTION SQRT(2) or FUNCTION MEAN(1 2
      *> 2)? Placed from the audit's draft, its confirmation UNDECIDED
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MAX PIC 99.
       01 WS-MOD PIC 99.
       01 WS-LEN PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(3 7 5) TO WS-MAX
           DISPLAY WS-MAX
           COMPUTE WS-MOD = FUNCTION MOD(17 5)
           DISPLAY WS-MOD
           MOVE FUNCTION LENGTH("ABCD") TO WS-LEN
           DISPLAY WS-LEN
           IF FUNCTION MIN(9 4 6) = 4
              DISPLAY "MIN OK"
           ELSE
              DISPLAY "MIN BAD"
           END-IF
           STOP RUN.
