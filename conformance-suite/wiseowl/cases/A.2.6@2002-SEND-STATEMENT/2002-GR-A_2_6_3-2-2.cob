      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-2-2
      *> rules: [2002-GR-A.2.6.3-2, 2002-GR-A.1.2.3-15]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR2: "each message or message segment will begin
      *> on the next available character position of the communication
      *> device". §2002:A.1.2.3 GR15: "it is not sent to the terminal,
      *> but constitutes the communication between the program and the
      *> MCS about the message being handled". A destination that
      *> delivers to no queue is a device: a file of lines, for
      *> messages of variable length, without vertical positioning.
      *> Which queues and destinations exist is the implementor's;
      *> WiseOwl COBOL's message control system reads them from
      *> mcs.json (docs/conformance/3.3/index.md), which the program
      *> writes first. Two messages are sent. The device holds one line
      *> for each, with the message and nothing of the CD. The rows are
      *> ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR2DEV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEF-FILE ASSIGN TO "mcs.json".
           SELECT DEV-FILE ASSIGN TO "DEV.out"
               FILE STATUS IS DEV-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  DEF-FILE.
       01  DEF-REC PIC X(40).
       FD  DEV-FILE.
       01  DEV-REC PIC X.
       WORKING-STORAGE SECTION.
       01  DEV-ST PIC XX.
       01  EOF-FLAG PIC X VALUE "N".
       01  LINE-BUF PIC X(20) VALUE SPACES.
       01  LINE-LEN PIC 99 VALUE 0.
       01  M1 PIC X(5) VALUE "HELLO".
       01  M2 PIC X(5) VALUE "WORLD".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS DST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DEF-FILE
           MOVE "{""destinations"":[{""name"":""DEV""}]}" TO DEF-REC
           WRITE DEF-REC
           CLOSE DEF-FILE
           MOVE 1 TO DC
           MOVE "DEV" TO DST
           MOVE 5 TO TL
           SEND OUT-CD FROM M1 WITH EMI
           SEND OUT-CD FROM M2 WITH EMI
           PERFORM SHOW-DEV THRU SHOW-DEV-EXIT
           STOP RUN.
       SHOW-DEV.
           MOVE "N" TO EOF-FLAG
           OPEN INPUT DEV-FILE
           IF DEV-ST NOT = "00"
               DISPLAY "NO DEVICE OUTPUT"
               GO TO SHOW-DEV-EXIT
           END-IF
           PERFORM UNTIL EOF-FLAG = "Y"
               READ DEV-FILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       EVALUATE DEV-REC
                           WHEN X"0A"
                               DISPLAY "[" LINE-BUF "]"
                               MOVE SPACES TO LINE-BUF
                               MOVE 0 TO LINE-LEN
                           WHEN X"0D"
                               CONTINUE
                           WHEN OTHER
                               ADD 1 TO LINE-LEN
                               MOVE DEV-REC TO LINE-BUF(LINE-LEN:1)
                       END-EVALUATE
               END-READ
           END-PERFORM
           CLOSE DEV-FILE.
       SHOW-DEV-EXIT.
           EXIT.
