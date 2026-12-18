      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-22
      *> rules: [2002-GR-A.1.2.3-22]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR22 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Which DISABLE OUTPUT/ENABLE
      *> OUTPUT/PURGE/SEND conditions must the MCS determine as errors,
      *> and which error key values from table A.2 must then appear in
      *> data-name-4? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDERRKEY.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-IX            PIC 9 VALUE 0.
000600 COMMUNICATION SECTION.
000700 CD  OUT-CD FOR OUTPUT
000800     DESTINATION COUNT IS OUT-COUNT
000900     TEXT LENGTH IS OUT-LEN
001000     STATUS KEY IS OUT-STATUS
001100     DESTINATION TABLE OCCURS 3 TIMES
001200     ERROR KEY IS OUT-ERR
001300     SYMBOLIC DESTINATION IS OUT-DEST.
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     MOVE 2 TO OUT-COUNT
001700     MOVE 0 TO OUT-LEN
001800     MOVE "00" TO OUT-STATUS
001900     PERFORM VARYING WS-IX FROM 1 BY 1 UNTIL WS-IX > 3
002000         MOVE "0" TO OUT-ERR (WS-IX)
002100         MOVE "DEST" TO OUT-DEST (WS-IX)
002200     END-PERFORM
002300     DISPLAY "COUNT " OUT-COUNT
002400     DISPLAY "STATUS " OUT-STATUS
002500     DISPLAY "ERR1 " OUT-ERR (1) " ERR2 " OUT-ERR (2)
002600     DISPLAY "DEST3 " OUT-DEST (3)
002700     STOP RUN.
