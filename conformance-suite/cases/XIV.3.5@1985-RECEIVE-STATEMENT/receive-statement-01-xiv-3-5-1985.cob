      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIV_3_5_2
      *> rules: [1985-FMT-XIV.3.5.2]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.5.2 (THE RECEIVE STATEMENT). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(80).
       COMMUNICATION SECTION.
       CD  INCD FOR INPUT.
       01  IN-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           RECEIVE INCD RECORD INTO WS-MSG
               NO DATA DISPLAY "NO DATA"
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-1
      *> rules: [1985-GR-XIV.3.5.4-1, 1985-GR-XIV.1.2-p2]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR1 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RCVQ.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  MSG-AREA          PIC X(80).
000700 COMMUNICATION SECTION.
000800 CD INQ FOR INPUT.
000900 01  INQ-REC.
001000     02  INQ-QUEUE     PIC X(12).
001100     02  INQ-SUBQ1     PIC X(12).
001200     02  INQ-SUBQ2     PIC X(12).
001300     02  INQ-SUBQ3     PIC X(12).
001400     02  INQ-DATE      PIC 9(6).
001500     02  INQ-TIME      PIC 9(8).
001600     02  INQ-SOURCE    PIC X(12).
001700     02  INQ-LEN       PIC 9(4).
001800     02  INQ-END-KEY   PIC X.
001900     02  INQ-STATUS    PIC XX.
002000     02  INQ-COUNT     PIC 9(6).
002100 PROCEDURE DIVISION.
002200 MAIN-PARA.
002300     MOVE "NOSUCHQUEUE" TO INQ-QUEUE.
002400     MOVE SPACES TO INQ-SUBQ1 INQ-SUBQ2 INQ-SUBQ3.
002500     RECEIVE INQ MESSAGE INTO MSG-AREA
002600         NO DATA CONTINUE.
002700     DISPLAY "STATUS " INQ-STATUS.
002800     EXIT PROGRAM.
       END PROGRAM RCVQ.
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-10
      *> rules: [1985-GR-XIV.3.5.4-10]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR10 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RCVPART.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  W-AREA PIC X(5).
000700 COMMUNICATION SECTION.
000800 CD CM-IN FOR INPUT.
000900 01  CM-REC.
001000     02 CM-QUEUE      PIC X(12).
001100     02 CM-SUB1       PIC X(12).
001200     02 CM-SUB2       PIC X(12).
001300     02 CM-SUB3       PIC X(12).
001400     02 CM-DATE       PIC 9(6).
001500     02 CM-TIME       PIC 9(8).
001600     02 CM-SOURCE     PIC X(12).
001700     02 CM-TEXT-LEN   PIC 9(4).
001800     02 CM-END-KEY    PIC X.
001900     02 CM-STATUS-KEY PIC XX.
002000     02 CM-MSG-COUNT  PIC 9(6).
002100 PROCEDURE DIVISION.
002200 P1.
002300     MOVE "QUEUE1" TO CM-QUEUE.
002400     MOVE SPACES TO CM-SUB1 CM-SUB2 CM-SUB3.
002500     RECEIVE CM-IN MESSAGE INTO W-AREA
002600         NO DATA DISPLAY "R"
002700         WITH DATA DISPLAY "R"
002800     END-RECEIVE.
002900     RECEIVE CM-IN MESSAGE INTO W-AREA
003000         NO DATA DISPLAY "R"
003100         WITH DATA DISPLAY "R"
003200     END-RECEIVE.
003300     DISPLAY "DONE".
003400     EXIT PROGRAM.
       END PROGRAM RCVPART.
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-11
      *> rules: [1985-GR-XIV.3.5.4-11]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR11 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.5.4 general rule 11: END-RECEIVE ends the
      * RECEIVE statement, so the statement after it is no part of a
      * phrase.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVGR11.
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
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""messages"":["
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """ONE"",""TWO""]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA 1"
           END-RECEIVE
           DISPLAY "AFTER 1".
           RECEIVE CIN MESSAGE INTO BUF
               WITH DATA DISPLAY "WITH DATA 2"
           END-RECEIVE
           DISPLAY "AFTER 2".
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA 3"
               WITH DATA DISPLAY "WITH DATA 3"
           END-RECEIVE
           DISPLAY "AFTER 3".
           EXIT PROGRAM.
       END PROGRAM RCVGR11.
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-2
      *> rules: [1985-GR-XIV.3.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR2 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVIO.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(80).
       COMMUNICATION SECTION.
       CD CDIO FOR I-O
           MESSAGE DATE IS CD-DATE
           MESSAGE TIME IS CD-TIME
           SYMBOLIC TERMINAL IS CD-TERM
           TEXT LENGTH IS CD-TLEN
           END KEY IS CD-EKEY
           STATUS KEY IS CD-SKEY.
       PROCEDURE DIVISION.
       P1.
           MOVE "TERM1" TO CD-TERM.
           RECEIVE CDIO MESSAGE INTO WS-MSG
               NO DATA CONTINUE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM RCVIO.
