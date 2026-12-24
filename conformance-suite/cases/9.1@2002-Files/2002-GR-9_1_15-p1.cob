      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p1
      *> rules: [2002-GR-9.1.15-p1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:9.1.15 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> UNLOCK after the first READ: a file connector's maximum of
      *> record locks is the implementor's and need be only one
      *> (§2002:12.3.4.8.3 GR7), so the test never holds two at once.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCKTST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT LF ASSIGN TO "LOCKF"
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS DYNAMIC
000900         RELATIVE KEY IS WS-KEY
001000         LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
001100         FILE STATUS IS WS-FS.
001200 DATA DIVISION.
001300 FILE SECTION.
001400 FD  LF.
001500 01  LF-REC PIC X(3).
001600 WORKING-STORAGE SECTION.
001700 01  WS-FS PIC XX.
001800 01  WS-KEY PIC 9(4).
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     OPEN OUTPUT LF
002200     MOVE 1 TO WS-KEY
002300     MOVE "AAA" TO LF-REC
002400     WRITE LF-REC
002500     MOVE 2 TO WS-KEY
002600     MOVE "BBB" TO LF-REC
002700     WRITE LF-REC
002800     CLOSE LF
002900     OPEN I-O LF
003000     MOVE 1 TO WS-KEY
003100     READ LF RECORD WITH LOCK
003200     DISPLAY LF-REC
003250     UNLOCK LF RECORDS
003300     MOVE 2 TO WS-KEY
003400     READ LF RECORD WITH LOCK
003500     DISPLAY LF-REC
003600     UNLOCK LF RECORDS
003700     CLOSE LF
003800     DISPLAY "DONE"
003900     STOP RUN.
