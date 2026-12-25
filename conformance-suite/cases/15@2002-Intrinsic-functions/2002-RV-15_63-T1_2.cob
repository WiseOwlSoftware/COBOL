      *>--- conformance-case
      *> id: 2002-RV-15_63-T1_2
      *> rules: [2002-RV-15.47-T1.6, 2002-RV-15.51-T1.6,
      *>    2014-RV-15.55-T1.6, 2014-RV-15.59-T1.6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of MAX and MIN for an integer and a numeric
      *> argument (§2002:15.47 Table 1 row 6, §2002:15.51 Table 1 row
      *> 6): the least of 3 and 2.5 is 2.5. Of type integer that line
      *> is 2.0.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MIXARG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-I PIC 9 VALUE 3.
000600 01 WS-N PIC 9V9 VALUE 2.5.
000700 01 WS-OUT PIC 9.9.
000800 PROCEDURE DIVISION.
000900     MOVE FUNCTION MAX (WS-I WS-N) TO WS-OUT
001000     DISPLAY WS-OUT
001100     MOVE FUNCTION MIN (WS-I WS-N) TO WS-OUT
001200     DISPLAY WS-OUT
001300     COMPUTE WS-OUT = FUNCTION MAX (1 0.5) + 0.2
001400     DISPLAY WS-OUT
001500     STOP RUN.
