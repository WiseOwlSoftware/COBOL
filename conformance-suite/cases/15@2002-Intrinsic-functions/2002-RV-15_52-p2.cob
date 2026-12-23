      *>--- conformance-case
      *> id: 2002-RV-15_52-p2
      *> rules: [2002-RV-15.52-p2, 2014-RV-15.6-T22.54,
      *>    2014-RV-15.60-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.52 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule (4): never DISPLAY an unedited numeric item. WS-N is
      *> PIC 9 and is DISPLAYed twice. 15.52 p2 makes MOD an integer
      *> function, so it may stand where an integer is required; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E      PIC -(3)9.
       01 WS-S      PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MOD(11 4) TO WS-E
           DISPLAY "MOD=" WS-E
           MOVE FUNCTION FACTORIAL(FUNCTION MOD(11 4)) TO WS-E
           DISPLAY "FAC=" WS-E
           MOVE FUNCTION MOD(-11 5) TO WS-E
           DISPLAY "NEG=" WS-E
           DISPLAY "REF=" WS-S(FUNCTION MOD(11 4):2)
           STOP RUN.
