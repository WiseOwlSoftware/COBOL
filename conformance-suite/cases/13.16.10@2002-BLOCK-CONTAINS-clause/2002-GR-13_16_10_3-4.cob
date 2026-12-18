      *>--- conformance-case
      *> id: 2002-GR-13_16_10_3-4
      *> rules: [2002-GR-13.16.10.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.10.3 GR4 (BLOCK CONTAINS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Does the 2002 text tie the physical record size
      *> set by BLOCK CONTAINS integer-1 TO integer-2 or integer-2 alone
      *> to anything a conforming program can observe, or is the
      *> blocking effect invisible to it? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. BLKTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F1 ASSIGN TO "BLKFILE1"
000700         ORGANIZATION IS SEQUENTIAL.
000800     SELECT F2 ASSIGN TO "BLKFILE2"
000900         ORGANIZATION IS SEQUENTIAL.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  F1
001300     BLOCK CONTAINS 2 TO 4 RECORDS.
001400 01  R1 PIC X(10).
001500 FD  F2
001600     BLOCK CONTAINS 2 RECORDS.
001700 01  R2 PIC X(10).
001800 WORKING-STORAGE SECTION.
001900 01  WS-EOF PIC X VALUE "N".
002000 01  WS-CNT PIC 9 VALUE 0.
002100 PROCEDURE DIVISION.
002200 MAIN-PARA.
002300     OPEN OUTPUT F1
002400     MOVE "ALPHA" TO R1
002500     WRITE R1
002600     MOVE "BETA" TO R1
002700     WRITE R1
002800     MOVE "GAMMA" TO R1
002900     WRITE R1
003000     CLOSE F1
003100     OPEN INPUT F1
003200     PERFORM UNTIL WS-EOF = "Y"
003300         READ F1
003400             AT END MOVE "Y" TO WS-EOF
003500             NOT AT END
003600                 ADD 1 TO WS-CNT
003700                 DISPLAY "F1 " R1
003800         END-READ
003900     END-PERFORM
004000     CLOSE F1
004100     DISPLAY "F1 COUNT " WS-CNT
004200     MOVE "N" TO WS-EOF
004300     MOVE 0 TO WS-CNT
004400     OPEN OUTPUT F2
004500     MOVE "ONE" TO R2
004600     WRITE R2
004700     MOVE "TWO" TO R2
004800     WRITE R2
004900     CLOSE F2
005000     OPEN INPUT F2
005100     PERFORM UNTIL WS-EOF = "Y"
005200         READ F2
005300             AT END MOVE "Y" TO WS-EOF
005400             NOT AT END
005500                 ADD 1 TO WS-CNT
005600                 DISPLAY "F2 " R2
005700         END-READ
005800     END-PERFORM
005900     CLOSE F2
006000     DISPLAY "F2 COUNT " WS-CNT
006100     STOP RUN.
