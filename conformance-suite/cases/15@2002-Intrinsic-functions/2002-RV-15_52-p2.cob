      *>--- conformance-case
      *> id: 2002-RV-15_52-p2
      *> rules: [2002-RV-15.52-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.52 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N      PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MOD(FUNCTION ORD-MAX(3 9 4) 5) TO WS-N
           DISPLAY "MAX=" WS-N
           MOVE FUNCTION MOD(FUNCTION ORD-MIN(3 9 4) 5) TO WS-N
           DISPLAY "MIN=" WS-N
           DISPLAY "CHR=" FUNCTION CHAR(FUNCTION ORD("B"))
           STOP RUN.
