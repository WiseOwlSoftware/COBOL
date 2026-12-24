      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-10-2
      *> rules: [2002-GR-A.1.2.3-10, 2002-GR-A.1.2.3-1,
      *>    2002-GR-A.2.5.3-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR10: "the content of the data item referenced
      *> by data-name-7 will contain spaces". §2002:A.1.2.3 GR1: "This
      *> information does not come from the terminal as part of the
      *> message." §2002:A.2.5.3 GR3: "The message, message segment, or
      *> portion of a message or segment is transferred to the
      *> receiving character positions of the area referenced by
      *> identifier-1 aligned to the left without space fill." Which
      *> queues and destinations exist is the implementor's; WiseOwl
      *> COBOL's message control system reads them from mcs.json
      *> (docs/conformance/3.3/index.md), which the program writes
      *> first. Two destinations feed the queue Q1; D1 has the source
      *> SRC1 and D2 has none. Each message is received with the name
      *> of its source, or spaces, in the CD, and the area holds only
      *> the message, at the left, with the rest of the area unchanged.
      *> The rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR10SRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "WXYZ".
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
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """sources"":[{""name"":""SRC1""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""D1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""Q1"",""source"":""SRC1""},"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "{""name"":""D2"",""deliverTo"":""Q1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 1 TO OUT-CNT.
           MOVE 4 TO OUT-LEN.
           MOVE "D2" TO OUT-DEST (1).
           SEND COUT FROM W WITH EMI.
           PERFORM RCV-ONE.
           MOVE "D1" TO OUT-DEST (1).
           SEND COUT FROM W WITH EMI.
           PERFORM RCV-ONE.
           STOP RUN.
       RCV-ONE.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE ALL "#" TO IN-SRC.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA"
               WITH DATA DISPLAY "RCV " IN-STAT " [" BUF "] SRC["
                   IN-SRC "]".
