      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_17_3-1
      *> rules: [1989-AR-A.2.17.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.17.3 AR1 (THE INTEGER-OF-DAY FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IODAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W  PIC 9(7).
       01  W-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (1601001).
           MOVE W TO W-E
           DISPLAY W-E.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (1602001).
           MOVE W TO W-E
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM IODAY.
      *>--- test
      *> id: g85_f36_02
      *> rules: [1989-FMT-A.2.17.2, 1989-AR-A.2.17.3-1, 1989-RV-A.2.17.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.17.2 - the format FUNCTION INTEGER-OF-DAY
      *> (argument-1) with a data item, a literal and an arithmetic
      *> expression (§1989:A.2.2 AR4) as argument-1, and the function
      *> used inside a larger arithmetic expression.
      *> §1989:A.2.17.4 RV1 - days after 1600-12-31: 1604366 is
      *> 1604-12-31 (1461), 2000060 is 2000-02-29 (145791), 1988213
      *> is 1988-07-31 (141561), 1601001 is 1; 2000060 less 2000001
      *> is 59. A leg fails if any form is refused or a value differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3602.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D  PIC 9(7) VALUE 1604366.
       01  W  PIC 9(7).
       01  W-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (D).
           MOVE W TO W-E
           DISPLAY W-E.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (2000060).
           MOVE W TO W-E
           DISPLAY W-E.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (1988000 + 213).
           MOVE W TO W-E
           DISPLAY W-E.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (1601001).
           MOVE W TO W-E
           DISPLAY W-E.
           COMPUTE W = FUNCTION INTEGER-OF-DAY (2000060)
                     - FUNCTION INTEGER-OF-DAY (2000001).
           MOVE W TO W-E
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3602.
      *>--- test
      *> id: 1989-GR-A_2_17_1-p1
      *> rules: [1989-GR-A.2.17.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.17.1 p1 (THE INTEGER-OF-DAY FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe integer-of-day-85: INTEGER-OF-DAY value; type integer (accepted where an integer argument is required)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PINTEGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           COMPUTE I = FUNCTION INTEGER-OF-DAY(1601001).
           IF I = 1
               DISPLAY "OK   INTEGER-OF-DAY value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-OF-DAY value 1"
           END-IF.
           COMPUTE I = FUNCTION INTEGER-OF-DAY(2000001).
           IF I = 145732
               DISPLAY "OK   INTEGER-OF-DAY value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-OF-DAY value 2"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER-OF-DAY(2000001) 7).
           IF I = 6
               DISPLAY "OK   INTEGER-OF-DAY is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-OF-DAY is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PINTEGE.
      *>--- test
      *> id: 1989-RV-A_2_17_4-1
      *> rules: [1989-RV-A.2.17.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.17.4 RV1 (THE INTEGER-OF-DAY FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INTDAY.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-N  PIC 9(7).
       01  WS-N-E PIC ZZZZZZ9.
000600 PROCEDURE DIVISION.
000700 P1.
000800     COMPUTE WS-N = FUNCTION INTEGER-OF-DAY (1601001).
           MOVE WS-N TO WS-N-E
000900     DISPLAY WS-N-E.
001000     COMPUTE WS-N = FUNCTION INTEGER-OF-DAY (1601365).
           MOVE WS-N TO WS-N-E
001100     DISPLAY WS-N-E.
001200     COMPUTE WS-N = FUNCTION INTEGER-OF-DAY (1602001).
           MOVE WS-N TO WS-N-E
001300     DISPLAY WS-N-E.
001400     COMPUTE WS-N = FUNCTION INTEGER-OF-DAY (1604060).
           MOVE WS-N TO WS-N-E
001500     DISPLAY WS-N-E.
001600     EXIT PROGRAM.
       END PROGRAM INTDAY.
