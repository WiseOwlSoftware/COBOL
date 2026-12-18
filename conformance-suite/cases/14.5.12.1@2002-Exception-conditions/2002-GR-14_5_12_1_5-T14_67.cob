      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_67
      *> rules: [2002-GR-14.5.12.1.5-T14.67]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 67 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: What resources a called program
      *> needs, and when they are "not available", is not stated. Can
      *> any conforming program force EC-PROGRAM-RESOURCES so its fatal
      *> effect or its declarative is seen? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINPRG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-FLAG PIC X(5) VALUE "CLEAR".
000600 PROCEDURE DIVISION.
000700 DECLARATIVES.
000800 RES-ERR SECTION.
000900     USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
001000 RES-ERR-PARA.
001100     MOVE "RAISE" TO WS-FLAG.
001200 END DECLARATIVES.
001300 MAIN-SECTION SECTION.
001400 MAIN-PARA.
001500     DISPLAY "BEFORE CALL".
001600     CALL "SUBPRG".
001700     DISPLAY "AFTER CALL".
001800     DISPLAY WS-FLAG.
001900     STOP RUN.
002000 IDENTIFICATION DIVISION.
002100 PROGRAM-ID. SUBPRG.
002200 PROCEDURE DIVISION.
002300 SUB-PARA.
002400     DISPLAY "IN SUBPRG".
002500     EXIT PROGRAM.
002600 END PROGRAM SUBPRG.
002700 END PROGRAM MAINPRG.
