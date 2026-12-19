      *>--- conformance-case
      *> id: SR-13_18_34_3-1
      *> rules: [SR-13.18.34.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.34.3 SR1 (LINAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.34.4 GR7d) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS WS-BODY LINES
               WITH FOOTING AT WS-FOOT
               LINES AT TOP WS-TOP
               LINES AT BOTTOM WS-BOT.
       01  PRT-REC            PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LIN.
           05  WS-BODY        PIC 99 VALUE 10.
           05  WS-FOOT        PIC 99 VALUE 8.
           05  WS-TOP         PIC 99 VALUE 2.
           05  WS-BOT         PIC 99 VALUE 2.
           05  WS-TAB         PIC 99 OCCURS 3 TIMES.
       01  WS-LC              PIC 9.
       01  WS-LC-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE LINAGE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER OPEN " WS-LC-E
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER WRITE " WS-LC-E
           CLOSE PRT-FILE
           STOP RUN.
