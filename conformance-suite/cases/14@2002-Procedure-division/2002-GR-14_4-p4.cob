      *>--- conformance-case
      *> id: 2002-GR-14_4-p4
      *> rules: [2002-GR-14.4-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4 p4 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IMPSTMT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC 9 VALUE 9.
000600 01 Y PIC 9 VALUE 1.
       01  X-E PIC X.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     ADD 5 TO X
001000         ON SIZE ERROR
001100             IF Y = 1
001200                 DISPLAY "A"
001300             ELSE
001400                 DISPLAY "B"
001500             END-IF
001600             DISPLAY "C"
001700         NOT ON SIZE ERROR
001800             DISPLAY "D"
001900     END-ADD
           MOVE X TO X-E
002000     DISPLAY X-E
002100     ADD 0 TO X
002200         ON SIZE ERROR
002300             DISPLAY "E"
002400         NOT ON SIZE ERROR
002500             IF Y = 2
002600                 DISPLAY "F"
002700             END-IF
002800             DISPLAY "G"
002900     END-ADD
003000     STOP RUN.
