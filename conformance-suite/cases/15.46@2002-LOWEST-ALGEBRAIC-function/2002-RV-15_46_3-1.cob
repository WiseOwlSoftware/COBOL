      *>--- conformance-case
      *> id: 2002-RV-15_46_3-1
      *> rules: [2002-RV-15.46.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46.3 RV1 (LOWEST-ALGEBRAIC function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> values follow RV1: S999 gives -999, 99V9(3) gives 0,
      *> $**,**9.99BCR gives -99999.99 and $**,**9.99 gives 0. But R1
      *> and R2 are unedited numeric items that the program DISPLAYs; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOWALG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 A1 PIC S999 VALUE 5.
000600 01 A2 PIC 99V9(3) VALUE 1.
000700 01 A3 PIC $**,**9.99BCR.
000800 01 A4 PIC $**,**9.99.
000900 01 R1 PIC -(5)9.
001000 01 R2 PIC -(6)9.99.
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     MOVE FUNCTION LOWEST-ALGEBRAIC(A1) TO R1
001400     DISPLAY R1
001500     MOVE FUNCTION LOWEST-ALGEBRAIC(A2) TO R1
001600     DISPLAY R1
001700     MOVE FUNCTION LOWEST-ALGEBRAIC(A3) TO R2
001800     DISPLAY R2
001900     MOVE FUNCTION LOWEST-ALGEBRAIC(A4) TO R2
002000     DISPLAY R2
002100     STOP RUN.
