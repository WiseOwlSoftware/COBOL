      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-7
      *> rules: [1985-GR-XIV.3.5.4-7]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR7 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.5.4 general rule 7: one execution returns no
      * more than one message (MESSAGE) or one segment (SEGMENT), and
      * the MCS passes no portion of a message until the entire
      * message is available to it.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVGR7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       01  T-E PIC X(2) VALUE "EE".
       01  T-F PIC X(2) VALUE "FF".
       01  IN-LEN-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-S1
           SYMBOLIC SUB-QUEUE-2 IS IN-S2
           SYMBOLIC SUB-QUEUE-3 IS IN-S3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 3 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""messages"":["
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """AAAAA"",""BBBBB"",{""segments"":[""CC"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """DD""]}]},{""name"":""HOLD""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""LOOP"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""HOLD""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           PERFORM RCV-MSG 2 TIMES.
           PERFORM RCV-SEG 2 TIMES.
           MOVE "HOLD" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE 1 TO OUT-CNT.
           MOVE "LOOP" TO OUT-DEST (1).
           MOVE 2 TO OUT-LEN.
           SEND COUT FROM T-E WITH ESI.
           DISPLAY "SEGMENT RELEASED " OUT-STAT.
           PERFORM RCV-SEG.
           SEND COUT FROM T-F WITH EMI.
           DISPLAY "MESSAGE RELEASED " OUT-STAT.
           PERFORM RCV-SEG 2 TIMES.
           EXIT PROGRAM.
       RCV-MSG.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO IN-LEN-E
               DISPLAY "MESSAGE " IN-LEN-E " " IN-END
                   " [" BUF "]".
       RCV-SEG.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO IN-LEN-E
               DISPLAY "SEGMENT " IN-LEN-E " " IN-END
                   " [" BUF "]".
       END PROGRAM RCVGR7.
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-8
      *> rules: [1985-GR-XIV.3.5.4-8]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR8 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVMSG.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA.
           05  MSG-CHAR PIC X OCCURS 80 TIMES.
       01  I PIC 999.
       01  START-POS PIC 999.
       01  RESULT PIC X(4) VALUE "PASS".
       01  GOT-MSG PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SUB-QUEUE-1 IS IN-SUB1
           SYMBOLIC SUB-QUEUE-2 IS IN-SUB2
           SYMBOLIC SUB-QUEUE-3 IS IN-SUB3
           TEXT LENGTH IS IN-LENGTH
           END KEY IS IN-END-KEY
           STATUS KEY IS IN-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "*" TO MSG-AREA.
           MOVE "QUEUE1" TO IN-QUEUE.
           MOVE SPACES TO IN-SUB1 IN-SUB2 IN-SUB3.
           MOVE "Y" TO GOT-MSG.
           RECEIVE CD-IN MESSAGE INTO MSG-AREA
               NO DATA MOVE "N" TO GOT-MSG.
           IF GOT-MSG = "Y" AND IN-STATUS = "00" AND IN-LENGTH < 80
               COMPUTE START-POS = IN-LENGTH + 1
               PERFORM CHECK-PARA VARYING I FROM START-POS BY 1
                   UNTIL I > 80.
           DISPLAY RESULT.
           EXIT PROGRAM.
       CHECK-PARA.
           IF MSG-CHAR (I) NOT = "*"
               MOVE "FAIL" TO RESULT.
       END PROGRAM RCVMSG.
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-9
      *> rules: [1985-GR-XIV.3.5.4-9]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR9 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RCVSEG.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. ANY-COMPUTER.
000600 OBJECT-COMPUTER. ANY-COMPUTER.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-AREA PIC X(10).
001000 COMMUNICATION SECTION.
001100 CD  IN-CD FOR INPUT.
001200 01  IN-CD-REC.
001300     02 IN-QUEUE  PIC X(12).
001400     02 IN-SQ1    PIC X(12).
001500     02 IN-SQ2    PIC X(12).
001600     02 IN-SQ3    PIC X(12).
001700     02 IN-DATE   PIC 9(6).
001800     02 IN-TIME   PIC 9(8).
001900     02 IN-SOURCE PIC X(12).
002000     02 IN-LENGTH PIC 9(4).
002100     02 IN-ENDKEY PIC X.
002200     02 IN-STATUS PIC XX.
002300     02 IN-COUNT  PIC 9(6).
002400 PROCEDURE DIVISION.
002500 P1.
002600     MOVE "INQ" TO IN-QUEUE.
002700     MOVE SPACES TO IN-SQ1 IN-SQ2 IN-SQ3.
002800     MOVE ALL "*" TO WS-AREA.
002900     RECEIVE IN-CD SEGMENT INTO WS-AREA
003000         NO DATA DISPLAY "NO DATA".
003100     DISPLAY WS-AREA.
003200     DISPLAY "STATUS " IN-STATUS.
003300     EXIT PROGRAM.
       END PROGRAM RCVSEG.
      *>--- test
      *> id: 1985-SR-XIV_3_5_3-1
      *> rules: [1985-SR-XIV.3.5.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.5.3 SR1 (THE RECEIVE STATEMENT). A refusal: the
      *> rule forbids line 13 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6170 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVCD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(80).
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT.
       01  IN-REC PIC X(87).
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-PARA.
           RECEIVE OUT-CD MESSAGE INTO WS-MSG.
           STOP RUN.
