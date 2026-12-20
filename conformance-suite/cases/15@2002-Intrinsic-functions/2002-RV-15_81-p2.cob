      *>--- conformance-case
      *> id: 2002-RV-15_81-p2
      *> rules: [2002-RV-15.81-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.81 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. YTOYTST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 W-YEAR PIC 9(4).
000600 01 W-INT  PIC S9(4).
       01  W-YEAR-E PIC ZZZ9.
000700 PROCEDURE DIVISION.
000800     MOVE FUNCTION YEAR-TO-YYYY(5, 50, 2000) TO W-YEAR
           MOVE W-YEAR TO W-YEAR-E
000900     DISPLAY W-YEAR-E
001000     MOVE FUNCTION YEAR-TO-YYYY(60, 50, 2000) TO W-YEAR
           MOVE W-YEAR TO W-YEAR-E
001100     DISPLAY W-YEAR-E
001200     COMPUTE W-INT = FUNCTION YEAR-TO-YYYY(60, 50, 2000) - 1900
001300     MOVE W-INT TO W-YEAR
           MOVE W-YEAR TO W-YEAR-E
001400     DISPLAY W-YEAR-E
001500     STOP RUN.
