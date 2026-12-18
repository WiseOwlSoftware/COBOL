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
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     MULTIPLY 3 BY A.
001400     DISPLAY A.
001500     MULTIPLY A BY 5 GIVING B.
001600     DISPLAY B.
001700     MULTIPLY C BY 2.5 GIVING D.
001800     DISPLAY D.
001900     STOP RUN.
