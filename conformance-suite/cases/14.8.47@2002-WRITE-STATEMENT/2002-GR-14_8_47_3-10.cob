      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-10
      *> rules: [2002-GR-14.8.47.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR10 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. WRSTAT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT OUT-FILE ASSIGN TO "WRSTAT.DAT"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS WS-STAT.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  OUT-FILE.
001200 01  OUT-REC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  WS-STAT PIC XX VALUE "ZZ".
001500 PROCEDURE DIVISION.
001600     OPEN OUTPUT OUT-FILE
001700     MOVE "ZZ" TO WS-STAT
001800     MOVE "HELLO" TO OUT-REC
001900     WRITE OUT-REC
002000     DISPLAY WS-STAT
002100     CLOSE OUT-FILE
002200     STOP RUN.
