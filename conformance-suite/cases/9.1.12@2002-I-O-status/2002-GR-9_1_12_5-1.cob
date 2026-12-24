      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-1
      *> rules: [2002-GR-9.1.12.5-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.5 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which input-output operation in a conforming program, if any,
      *> must produce I-O status 30, rather than leaving that
      *> permanent-error condition to the implementor? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The status is shown in the declarative, which ends with STOP
      *> RUN: after the USE procedure for a fatal status (38,
      *> §2002:9.1.12.5 GR6) the implementor may either continue or
      *> terminate the run unit (§2002:9.1.12 p3).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IOST30.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT TFILE ASSIGN TO "IOST30F"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS WS-STAT.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  TFILE.
001200 01  TREC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  WS-STAT PIC XX.
001500     88 STAT-PERM-NOINFO VALUE "30".
001600 PROCEDURE DIVISION.
001700 DECLARATIVES.
001800 ERR-SECT SECTION.
001900     USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
002000 ERR-PARA.
002100     DISPLAY WS-STAT
002110     IF STAT-PERM-NOINFO
002120         DISPLAY "STATUS 30"
002130     ELSE
002140         DISPLAY "NOT 30"
002150     END-IF
002160     STOP RUN.
002200 END DECLARATIVES.
002300 MAIN-SECT SECTION.
002400 MAIN-PARA.
002500     OPEN OUTPUT TFILE
002600     DISPLAY WS-STAT
002700     MOVE "ABCDEFGHIJ" TO TREC
002800     WRITE TREC
002900     CLOSE TFILE WITH LOCK
003000     DISPLAY WS-STAT
003100     OPEN INPUT TFILE
003200     STOP RUN.
