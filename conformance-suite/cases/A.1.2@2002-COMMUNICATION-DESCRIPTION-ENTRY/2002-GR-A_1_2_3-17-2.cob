      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-17-2
      *> rules: [2002-GR-A.1.2.3-17]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR17 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D17.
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
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1""},{""name"":""Q2""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""D1"",""deliverTo"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """Q1""},{""name"":""D2"",""deliverTo"":""Q2""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE "D1" TO OUT-DEST (1).
           MOVE "D2" TO OUT-DEST (2).
           MOVE 5 TO OUT-LEN.
           MOVE 3 TO OUT-CNT.
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "COUNT 3 " OUT-STAT.
           MOVE 0 TO OUT-CNT.
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "COUNT 0 " OUT-STAT.
           MOVE "Q1" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q1 " IN-CNT.
           MOVE "Q2" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q2 " IN-CNT.
           MOVE 2 TO OUT-CNT.
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "COUNT 2 " OUT-STAT.
           MOVE "Q1" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q1 " IN-CNT.
           MOVE "Q2" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q2 " IN-CNT.
           STOP RUN.
