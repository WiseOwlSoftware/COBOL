      *>--- conformance-case
      *> id: 2002-GR-A_1_2_4-TA_1-2
      *> rules: [2002-GR-A.1.2.4-TA.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.4 Table A.1 (Communication description entry). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TA1B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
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
           MOVE "{""queues"":[{""name"":""Q1""}],""destinations"":["
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "{""name"":""D1"",""deliverTo"":""Q1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE 0 TO OUT-LEN.
           MOVE "XX" TO OUT-STAT.
           SEND COUT FROM MSG.
           DISPLAY "SEND LEN0 NOIND " OUT-STAT.
           MOVE 5 TO OUT-LEN.
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1).
           PURGE COUT.
           DISPLAY "PURGE NONE " OUT-STAT " " OUT-ERR (1).
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1).
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "SEND OK    " OUT-STAT " " OUT-ERR (1).
           STOP RUN.
