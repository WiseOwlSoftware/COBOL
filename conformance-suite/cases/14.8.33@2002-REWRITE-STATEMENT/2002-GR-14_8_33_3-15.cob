      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-15
      *> rules: [2002-GR-14.8.33.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR15 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since GR15 leaves bytes beyond record-name-1
      *> undefined, what output, if any, could show this rule applied
      *> rather than one ignoring it, e.g. space-padding? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWGR15.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F ASSIGN TO "RWFILE"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS FS.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  F
001200     RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
001300         DEPENDING ON WS-LEN.
001400 01  REC-LONG  PIC X(10).
001500 01  REC-SHORT PIC X(5).
001600 WORKING-STORAGE SECTION.
001700 01  WS-LEN    PIC 99.
001800 01  FS        PIC XX.
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     OPEN OUTPUT F
002200     MOVE 10 TO WS-LEN
002300     MOVE "0123456789" TO REC-LONG
002400     WRITE REC-LONG
002500     CLOSE F
002600     OPEN I-O F
002700     READ F
002800     MOVE "ABCDE" TO REC-SHORT
002900     MOVE 10 TO WS-LEN
003000     REWRITE REC-SHORT
003100     CLOSE F
003200     OPEN INPUT F
003300     READ F
003400     DISPLAY REC-LONG(1:5)
003500     DISPLAY WS-LEN
003600     CLOSE F
003700     STOP RUN.
