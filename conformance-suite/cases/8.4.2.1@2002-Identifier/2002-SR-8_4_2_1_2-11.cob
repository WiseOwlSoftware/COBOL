      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-11
      *> rules: [2002-SR-8.4.2.1.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR11 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LCTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT PRT-FILE ASSIGN TO "LCOUT"
000700         ORGANIZATION IS SEQUENTIAL.
000800 DATA DIVISION.
000900 FILE SECTION.
001000 FD  PRT-FILE
001100     LINAGE IS 10 LINES.
001200 01  PRT-REC PIC X(20).
001300 WORKING-STORAGE SECTION.
001400 01  WS-N PIC 9(2).
       01  WS-N-E PIC Z9.
001500 PROCEDURE DIVISION.
001600     OPEN OUTPUT PRT-FILE
001700     MOVE LINAGE-COUNTER TO WS-N
           MOVE WS-N TO WS-N-E
001800     DISPLAY WS-N-E
001900     IF LINAGE-COUNTER = 1
002000         DISPLAY "LC OK"
002100     ELSE
002200         DISPLAY "LC BAD"
002300     END-IF
002400     CLOSE PRT-FILE
002500     STOP RUN.
