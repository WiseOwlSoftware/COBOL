      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_29
      *> rules: [2002-GR-14.5.12.1.5-T14.29]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 29 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Since the conditions yielding I-O
      *> status 9x are implementor-defined, which standard-defined
      *> program, if any, must raise EC-I-O-IMP so its effect can be
      *> observed? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXCIOIMP.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SEQ-FILE ASSIGN TO "SEQFILE"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS WS-STAT.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  SEQ-FILE.
001200 01  SEQ-REC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  WS-STAT.
001500     05  WS-STAT-1 PIC X.
001600     05  WS-STAT-2 PIC X.
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT SEQ-FILE
002000     DISPLAY "OPEN-OUT " WS-STAT
002100     MOVE "ABCDEFGHIJ" TO SEQ-REC
002200     WRITE SEQ-REC
002300     DISPLAY "WRITE " WS-STAT
002400     CLOSE SEQ-FILE
002500     DISPLAY "CLOSE " WS-STAT
002600     OPEN INPUT SEQ-FILE
002700     DISPLAY "OPEN-IN " WS-STAT
002800     MOVE SPACES TO SEQ-REC
002900     READ SEQ-FILE
003000     DISPLAY "READ " WS-STAT " " SEQ-REC
003100     IF WS-STAT-1 = "9"
003200         DISPLAY "EC-I-O-IMP STATUS 9X"
003300     ELSE
003400         DISPLAY "NO 9X STATUS"
003500     END-IF
003600     CLOSE SEQ-FILE
003700     STOP RUN.
