      *>--- conformance-case
      *> id: 2002-SR-14_4-p7
      *> rules: [2002-SR-14.4-p7, 2014-SR-14.5-p7, 2014-SR-14.5-p6,
      *>    2002-SR-14.4-p6, 2002-GR-14.4-p5, 2014-GR-14.5-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.4 p7 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IMPSTMT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC 9 VALUE 9.
       01  X-E PIC X.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     ADD 1 TO X
000900         ON SIZE ERROR
001000             DISPLAY "SIZE1"
001100             DISPLAY "SIZE2"
001200         NOT ON SIZE ERROR
001300             DISPLAY "NOT1"
001400             DISPLAY "NOT2"
001500     END-ADD
001600     MOVE 1 TO X
001700     ADD 1 TO X
001800         ON SIZE ERROR
001900             DISPLAY "SIZE3"
002000             DISPLAY "SIZE4"
002100         NOT ON SIZE ERROR
002200             DISPLAY "NOT3"
002300             DISPLAY "NOT4"
002400     END-ADD
002500     ADD 1 TO X
002600         ON SIZE ERROR
002700             DISPLAY "P1"
002800             DISPLAY "P2".
002900     DISPLAY "AFTER"
           MOVE X TO X-E
003000     DISPLAY X-E
003100     STOP RUN.
