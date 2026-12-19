      *>--- conformance-case
      *> id: 2002-GR-13_16_10_3-4
      *> rules: [2002-GR-13.16.10.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.10.3 GR4 (BLOCK CONTAINS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: integer-2 represents the exact size of the
      *> physical record; integer-1 TO integer-2 give its minimum and
      *> maximum. Logical records read back do not depend on blocking;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR1: the clause is not required when 'the hardware
      *> device assigned to the file has one and only one physical
      *> record size' or blocking 'is specified in the operating
      *> environment'. How records map to physical blocks is left to the
      *> device; no program can observe it; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
002100 01  WS-CNT-E PIC Z9.
002200 PROCEDURE DIVISION.
002300 MAIN-PARA.
002400     OPEN OUTPUT F1
002500     MOVE "ALPHA" TO R1
002600     WRITE R1
002700     MOVE "BETA" TO R1
002800     WRITE R1
002900     MOVE "GAMMA" TO R1
003000     WRITE R1
003100     CLOSE F1
003200     OPEN INPUT F1
003300     PERFORM UNTIL WS-EOF = "Y"
003400         READ F1
003500             AT END MOVE "Y" TO WS-EOF
003600             NOT AT END
003700                 ADD 1 TO WS-CNT
003800                 DISPLAY "F1 " R1
003900         END-READ
004000     END-PERFORM
004100     CLOSE F1
004200     MOVE WS-CNT TO WS-CNT-E
004300     DISPLAY "F1 COUNT " WS-CNT-E
004400     MOVE "N" TO WS-EOF
004500     MOVE 0 TO WS-CNT
004600     OPEN OUTPUT F2
004700     MOVE "ONE" TO R2
004800     WRITE R2
004900     MOVE "TWO" TO R2
005000     WRITE R2
005100     CLOSE F2
005200     OPEN INPUT F2
005300     PERFORM UNTIL WS-EOF = "Y"
005400         READ F2
005500             AT END MOVE "Y" TO WS-EOF
005600             NOT AT END
005700                 ADD 1 TO WS-CNT
005800                 DISPLAY "F2 " R2
005900         END-READ
006000     END-PERFORM
006100     CLOSE F2
006200     MOVE WS-CNT TO WS-CNT-E
006300     DISPLAY "F2 COUNT " WS-CNT-E
006400     STOP RUN.
