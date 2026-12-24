      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-10-2
      *> rules: [2002-GR-A.2.6.3-10, 2002-GR-A.2.6-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR10: "The MCS will recognize these indications
      *> and establish whatever is necessary to maintain segment,
      *> message, or group control." §2002:A.2.6 p1: "The SEND
      *> statement causes a message, a message segment, or a portion of
      *> a message or segment to be released to one or more output
      *> queues maintained by the message control system (MCS)." Which
      *> queues and destinations exist is the implementor's; WiseOwl
      *> COBOL's message control system reads them from mcs.json
      *> (docs/conformance/3.3/index.md), which the program writes
      *> first. The destination LOOP feeds the queue HOLD. The count of
      *> HOLD rises with EMI and with EGI and not with ESI, and the
      *> three segments come back with the end keys 1, 2 and 3. The
      *> rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SND10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF  PIC X(10).
       01  T-A  PIC X(2)  VALUE "AA".
       01  T-B  PIC X(2)  VALUE "BB".
       01  T-C  PIC X(2)  VALUE "CC".
       01  CNT-E PIC ZZZZZ9.
       01  LEN-E PIC ZZZ9.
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
           MOVE "{""queues"":[{""name"":""HOLD""}],"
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
           MOVE "HOLD" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE 1 TO OUT-CNT.
           MOVE "LOOP" TO OUT-DEST (1).
           MOVE 2 TO OUT-LEN.
           SEND COUT FROM T-A WITH ESI.
           PERFORM SHOW-CNT.
           SEND COUT FROM T-B WITH EMI.
           PERFORM SHOW-CNT.
           SEND COUT FROM T-C WITH EGI.
           PERFORM SHOW-CNT.
           PERFORM RCV-SEG 3 TIMES.
           STOP RUN.
       SHOW-CNT.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO CNT-E.
           DISPLAY "COUNT " OUT-STAT " " CNT-E.
       RCV-SEG.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO LEN-E
               DISPLAY "SEGMENT " LEN-E " " IN-END " [" BUF "]"
           END-RECEIVE.
