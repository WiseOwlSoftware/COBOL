      *>--- conformance-case
      *> id: FMT-12_4_5_12_2
      *> rules: [FMT-12.4.5.12.2, 2014-FMT-12.4.4.11.1]
      *> accept: {from: 2014}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.12.2 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.4.5.12.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SPLITK.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IX-FILE ASSIGN TO "SPLITK.DAT"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
000900         RECORD KEY IS FULL-KEY SOURCE IS K-A K-B
001000         FILE STATUS IS WS-STAT.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  IX-FILE.
001400 01  IX-REC.
001500     05 K-B     PIC X.
001600     05 K-A     PIC X.
001700     05 IX-DATA PIC X(4).
001800 WORKING-STORAGE SECTION.
001900 01  WS-STAT    PIC XX.
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT IX-FILE
002300     MOVE "1" TO K-B
002400     MOVE "B" TO K-A
002500     MOVE "REC1" TO IX-DATA
002600     WRITE IX-REC
002700     CLOSE IX-FILE
002800     OPEN INPUT IX-FILE
002900     READ IX-FILE NEXT RECORD
003000         AT END
003100             DISPLAY "EMPTY"
003200         NOT AT END
003300             DISPLAY IX-DATA " " K-A K-B
003400     END-READ
003500     CLOSE IX-FILE
003600     STOP RUN.
