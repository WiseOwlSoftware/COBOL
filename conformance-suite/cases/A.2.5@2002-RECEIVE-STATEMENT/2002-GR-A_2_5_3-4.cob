      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-4
      *> rules: [2002-GR-A.2.5.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.3 GR4 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG            PIC X(80).
       01 WS-CNT            PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-REC.
          05 CD-QUEUE       PIC X(12).
          05 CD-SUBQ1       PIC X(12).
          05 CD-SUBQ2       PIC X(12).
          05 CD-SUBQ3       PIC X(12).
          05 CD-MSG-DATE    PIC 9(6).
          05 CD-MSG-TIME    PIC 9(8).
          05 CD-SOURCE      PIC X(12).
          05 CD-TEXT-LEN    PIC 9(4).
          05 CD-END-KEY     PIC X.
          05 CD-STATUS-KEY  PIC XX.
          05 CD-MSG-COUNT   PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO CD-IN-REC
           MOVE "INQUEUE" TO CD-QUEUE
           RECEIVE CD-IN MESSAGE INTO WS-MSG
               NO DATA
                   ADD 1 TO WS-CNT
               WITH DATA
                   ADD 1 TO WS-CNT
           END-RECEIVE
           DISPLAY "COUNT " WS-CNT
           DISPLAY "AFTER RECEIVE"
           STOP RUN.
