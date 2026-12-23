      *>--- conformance-case
      *> id: 2002-RV-15_19-p2
      *> rules: [2002-RV-15.19-p2, 2014-RV-15.6-T22.15,
      *>    2014-RV-15.21-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.19 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.19 p2: DAY-OF-INTEGER's type is integer. The test DISPLAYs
      *> unedited PIC 9 items, which the suite's portability rules
      *> forbid; edited items must be DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E8    PIC Z(7)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION DAY-OF-INTEGER (6) TO WS-E8
           DISPLAY WS-E8
           MOVE FUNCTION MOD (FUNCTION DAY-OF-INTEGER (6) 1000)
             TO WS-E8
           DISPLAY WS-E8
           MOVE FUNCTION INTEGER-OF-DAY (FUNCTION DAY-OF-INTEGER (6))
             TO WS-E8
           DISPLAY WS-E8
           MOVE FUNCTION FACTORIAL
                (FUNCTION MOD (FUNCTION DAY-OF-INTEGER (6) 10))
             TO WS-E8
           DISPLAY WS-E8
           STOP RUN.
