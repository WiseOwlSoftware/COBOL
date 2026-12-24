      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-2-2
      *> rules: [2002-GR-A.2.3.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.3 GR2 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENAGR2D.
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
           DESTINATION TABLE OCCURS 3 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""subQueues"":[{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""S1""},{""name"":""S2""}]}],""sources"":[{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""T1""}],""destinations"":[{""name"":""D1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""Q1/S1"",""source"":""T1""},{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""D2"",""deliverTo"":""Q1/S2"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """source"":""T1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE 2 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE "D2" TO OUT-DEST (2).
           MOVE 5 TO OUT-LEN.
           MOVE "XX" TO IN-STAT.
           DISABLE INPUT CIN.
           DISPLAY "DIS Q1      " IN-STAT.
           MOVE SPACES TO IN-S1.
           MOVE "XX" TO IN-STAT.
           ENABLE INPUT CIN.
           DISPLAY "ENA Q1      " IN-STAT.
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "SEND 2      " OUT-STAT.
           MOVE "S1" TO IN-S1.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q1 S1 COUNT " IN-CNT.
           MOVE "S2" TO IN-S1.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q1 S2 COUNT " IN-CNT.
           STOP RUN.
