      *>--- conformance-case
      *> id: 2002-GR-14_8_25_3-3
      *> rules: [2002-GR-14.8.25.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.25.3 GR3 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR3:
      *> product equals (multiplier * multiplicand): 3*4=12, 12*5=60,
      *> 1.5*2.5=3.75. But the test DISPLAYs unedited numeric items A, B
      *> and D; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MULTTEST.
000300 OPTIONS.
000400     ARITHMETIC IS STANDARD.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01  A    PIC 9(3) VALUE 4.
000800 01  B    PIC 9(3) VALUE 0.
000900 01  C    PIC 9V9  VALUE 1.5.
001000 01  D    PIC 9V99 VALUE 0.
001100 01  E-INT PIC ZZ9.
001200 01  E-DEC PIC 9.99.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     MULTIPLY 3 BY A.
001600     MOVE A TO E-INT.
001700     DISPLAY E-INT.
001800     MULTIPLY A BY 5 GIVING B.
001900     MOVE B TO E-INT.
002000     DISPLAY E-INT.
002100     MULTIPLY C BY 2.5 GIVING D.
002200     MOVE D TO E-DEC.
002300     DISPLAY E-DEC.
002400     STOP RUN.
