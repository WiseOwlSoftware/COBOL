      *>--- conformance-case
      *> id: GR-14_9_6_4-9
      *> rules: [GR-14.9.6.4-9]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.4 GR9 (CLOSE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.6.4 GR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CLOSELK.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F1 ASSIGN TO "CLOSELK.DAT"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS FS1.
000900     SELECT F2 ASSIGN TO "CLOSELK.DAT"
001000         ORGANIZATION IS SEQUENTIAL
001100         FILE STATUS IS FS2.
001200 DATA DIVISION.
001300 FILE SECTION.
001400 FD  F1.
001500 01  R1 PIC X(5).
001600 FD  F2.
001700 01  R2 PIC X(5).
001800 WORKING-STORAGE SECTION.
001900 01  FS1 PIC XX.
002000 01  FS2 PIC XX.
002100 PROCEDURE DIVISION.
002200     OPEN OUTPUT F1
002300     MOVE "HELLO" TO R1
002400     WRITE R1
002500     CLOSE F1
002600     OPEN I-O SHARING WITH NO OTHER F1
002700     DISPLAY "OPEN1 " FS1
002800     CLOSE F1
002900     DISPLAY "CLOSE1 " FS1
003000     OPEN INPUT SHARING WITH READ ONLY F2
003100     DISPLAY "OPEN2 " FS2
003200     READ F2
003300     DISPLAY "READ2 " FS2 " " R2
003400     CLOSE F2
003500     STOP RUN.
