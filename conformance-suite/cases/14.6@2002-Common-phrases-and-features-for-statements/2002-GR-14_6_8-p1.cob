      *>--- conformance-case
      *> id: 2002-GR-14_6_8-p1
      *> rules: [2002-GR-14.6.8-p1]
      *> accept: [2002]
      *> requires: [2002-B.3-24, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.6.8 p1 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RETRYT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F1 ASSIGN TO "RETRYF.DAT"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS FS1.
000900     SELECT F2 ASSIGN TO "RETRYF.DAT"
001000         ORGANIZATION IS SEQUENTIAL
001100         FILE STATUS IS FS2.
001200 DATA DIVISION.
001300 FILE SECTION.
001400 FD  F1.
001500 01  F1-REC PIC X(5).
001600 FD  F2.
001700 01  F2-REC PIC X(5).
001800 WORKING-STORAGE SECTION.
001900 01  FS1 PIC XX.
002000 01  FS2 PIC XX.
002100 PROCEDURE DIVISION.
002200     OPEN OUTPUT SHARING WITH NO OTHER F1
002300     OPEN INPUT RETRY 2 TIMES F2
002400     DISPLAY FS2
002500     CLOSE F1
002600     STOP RUN.
