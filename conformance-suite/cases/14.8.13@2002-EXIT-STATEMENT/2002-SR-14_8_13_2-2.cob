      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-2
      *> rules: [2002-SR-14.8.13.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.2 SR2 (EXIT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR2:
      *> "The EXIT statement shall not be specified in a declarative
      *> procedure for which the GLOBAL phrase is specified"; a
      *> non-GLOBAL declarative with EXIT is the permitted form; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXITDECL.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT INFILE ASSIGN TO "INFILE"
000700         ORGANIZATION IS SEQUENTIAL.
000800 DATA DIVISION.
000900 FILE SECTION.
001000 FD  INFILE.
001100 01  IN-REC PIC X(10).
001200 WORKING-STORAGE SECTION.
001300 01  WS-COUNT PIC 9 VALUE 0.
001350 01  WS-COUNT-E PIC Z.
001400 PROCEDURE DIVISION.
001500 DECLARATIVES.
001600 IN-ERR SECTION.
001700     USE AFTER STANDARD EXCEPTION PROCEDURE ON INFILE.
001800 IN-ERR-PARA.
001900     ADD 1 TO WS-COUNT.
002000 IN-ERR-EXIT.
002100     EXIT.
002200 END DECLARATIVES.
002300 MAIN-SECTION SECTION.
002400 MAIN-PARA.
002500     DISPLAY "START".
002600     PERFORM STEP-PARA.
002650     MOVE WS-COUNT TO WS-COUNT-E.
002700     DISPLAY "COUNT " WS-COUNT-E.
002800     DISPLAY "END".
002900     STOP RUN.
003000 STEP-PARA.
003100     ADD 2 TO WS-COUNT.
003200 STEP-EXIT.
003300     EXIT.
