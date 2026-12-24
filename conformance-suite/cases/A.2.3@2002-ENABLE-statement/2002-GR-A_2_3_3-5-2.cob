      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-5-2
      *> rules: [2002-GR-A.2.3.3-5]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.3 GR5 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENAGR5D.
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
           MOVE "{""queues"":[{""name"":""Q1""},{""name"":""Q2""},"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "{""name"":""Q3""}],""destinations"":[{""name"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """D1"",""deliverTo"":""Q1""},{""name"":""D2"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""Q2""},{""name"":""D3"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""Q3""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE "D1" TO OUT-DEST (1).
           MOVE "D2" TO OUT-DEST (2).
           MOVE "D3" TO OUT-DEST (3).
           MOVE 5 TO OUT-LEN.
           MOVE 3 TO OUT-CNT.
           MOVE "XX" TO OUT-STAT.
           DISABLE OUTPUT COUT.
           DISPLAY "DIS CNT 3   " OUT-STAT.
           MOVE 2 TO OUT-CNT.
           MOVE "XX" TO OUT-STAT.
           ENABLE OUTPUT COUT.
           DISPLAY "ENA CNT 2   " OUT-STAT.
           MOVE 3 TO OUT-CNT.
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1) OUT-ERR (2) OUT-ERR (3).
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "SEND CNT 3  " OUT-STAT " "
               OUT-ERR (1) OUT-ERR (2) OUT-ERR (3).
           MOVE "Q1" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q1 COUNT    " IN-CNT.
           MOVE "Q2" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q2 COUNT    " IN-CNT.
           MOVE "Q3" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "Q3 COUNT    " IN-CNT.
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1) OUT-ERR (2) OUT-ERR (3).
           ENABLE OUTPUT COUT.
           DISPLAY "ENA CNT 3   " OUT-STAT " "
               OUT-ERR (1) OUT-ERR (2) OUT-ERR (3).
           STOP RUN.
