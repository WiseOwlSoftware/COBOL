      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-5-2
      *> rules: [2002-GR-A.2.5.3-5]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.3 GR5 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCV5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF PIC X(6).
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
           MOVE "{""queues"":[{""name"":""Q1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "A NO DATA"
               WITH DATA DISPLAY "A WITH DATA"
           END-RECEIVE.
           DISPLAY "A-END " IN-STAT.
           MOVE "NOSUCH" TO IN-Q.
           MOVE "XX" TO IN-STAT.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "C NO DATA"
               WITH DATA DISPLAY "C WITH DATA"
           END-RECEIVE.
           DISPLAY "C-END " IN-STAT.
           MOVE "Q1" TO IN-Q.
           MOVE "NOSUB" TO IN-S1.
           MOVE "XX" TO IN-STAT.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA DISPLAY "C2 NO DATA"
               WITH DATA DISPLAY "C2 WITH DATA"
           END-RECEIVE.
           DISPLAY "C2-END " IN-STAT.
           STOP RUN.
