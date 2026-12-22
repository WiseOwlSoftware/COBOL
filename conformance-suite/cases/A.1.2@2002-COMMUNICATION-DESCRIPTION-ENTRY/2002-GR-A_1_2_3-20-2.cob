      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-20-2
      *> rules: [2002-GR-A.1.2.3-20]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR20: the symbolic destination holds a name
      *> "previously known to the MCS", formed as a system-name.
      *> Letter case is not significant in a COBOL word, so d1
      *> designates the destination the MCS holds as D1; an unknown
      *> name answers 20 with its error key 1. NOT PORTABLE: the
      *> implementor defines how names are made known to the MCS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR20LOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEF-FILE ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  DEF-FILE.
       01  DEF-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10).
       01  OUT-MSG PIC X(10) VALUE "HELLOWORLD".
       01  IN-COUNT-E PIC ZZZZZ9.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC PIC X(87).
       CD  OUTCD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DEF-FILE.
           MOVE
           "{""queues"":[{""name"":""Q1""}],""destinations"":["
               TO DEF-REC.
           WRITE DEF-REC.
           MOVE
           "{""name"":""D1"",""deliverTo"":""Q1""}]}"
               TO DEF-REC.
           WRITE DEF-REC.
           CLOSE DEF-FILE.
           MOVE 5 TO OUT-LEN.
           MOVE 1 TO OUT-COUNT.
           MOVE "d1" TO OUT-DEST (1).
           SEND OUTCD FROM OUT-MSG WITH EMI.
           DISPLAY "KNOWN " OUT-STATUS.
           MOVE "NOPE" TO OUT-DEST (1).
           SEND OUTCD FROM OUT-MSG WITH EMI.
           DISPLAY "UNKNOWN " OUT-STATUS " " OUT-ERR (1).
           MOVE 2 TO OUT-COUNT.
           MOVE "d1" TO OUT-DEST (1).
           MOVE "NOPE" TO OUT-DEST (2).
           SEND OUTCD FROM OUT-MSG WITH EMI.
           DISPLAY "MIXED " OUT-STATUS " " OUT-ERR (1) OUT-ERR (2).
           MOVE SPACES TO CDIN-REC.
           MOVE "Q1" TO IN-QUEUE.
           ACCEPT CDIN MESSAGE COUNT.
           MOVE IN-COUNT TO IN-COUNT-E
           DISPLAY "DELIVERED " IN-COUNT-E.
           STOP RUN.
