      *>--- conformance-case
      *> id: GR-14_9_30_4-22
      *> rules: [GR-14.9.30.4-22, GR-14.9.30.4-21]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2023:9.1.16, NOTE).
      *> §2023:14.9.30.4 GR22 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.30.4 GR22) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ADVLOCK.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F1 ASSIGN TO "ADVLK.DAT"
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS SEQUENTIAL
000900         LOCK MODE IS MANUAL
001000         FILE STATUS IS WS-FS1.
001100     SELECT F2 ASSIGN TO "ADVLK.DAT"
001200         ORGANIZATION IS RELATIVE
001300         ACCESS MODE IS SEQUENTIAL
001350         LOCK MODE IS MANUAL
001400         FILE STATUS IS WS-FS2.
001500 DATA DIVISION.
001600 FILE SECTION.
001700 FD  F1 BLOCK CONTAINS 1 RECORDS.
001800 01  R1              PIC X(5).
001900 FD  F2 BLOCK CONTAINS 1 RECORDS.
002000 01  R2              PIC X(5).
002100 WORKING-STORAGE SECTION.
002200 01  WS-FS1          PIC XX.
002300 01  WS-FS2          PIC XX.
002400 01  WS-EOF          PIC X VALUE "N".
002500 PROCEDURE DIVISION.
002600 MAIN-PARA.
002700     OPEN OUTPUT F1
002800     MOVE "REC A" TO R1
002900     WRITE R1
003000     MOVE "REC B" TO R1
003100     WRITE R1
003200     MOVE "REC C" TO R1
003300     WRITE R1
003400     CLOSE F1
003500     OPEN I-O SHARING WITH ALL OTHER F1
003600     READ F1 NEXT RECORD
003700     READ F1 NEXT RECORD WITH LOCK
003800     OPEN INPUT SHARING WITH ALL OTHER F2
003900     PERFORM UNTIL WS-EOF = "Y"
004000         READ F2 NEXT RECORD ADVANCING ON LOCK
004100             AT END
004200                 MOVE "Y" TO WS-EOF
004300             NOT AT END
004400                 DISPLAY R2
004500         END-READ
004600     END-PERFORM
004700     CLOSE F2
004800     CLOSE F1
004900     DISPLAY "END"
005000     STOP RUN.
