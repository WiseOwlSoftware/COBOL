      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-7-2
      *> rules: [2002-GR-A.2.6.3-7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR7: "the message does not logically exist for
      *> the MCS and hence shall not be sent to a destination". A
      *> destination that delivers to no queue is a device: a file of
      *> lines, for messages of variable length, without vertical
      *> positioning. Which queues and destinations exist is the
      *> implementor's; WiseOwl COBOL's message control system reads
      *> them from mcs.json (docs/conformance/3.3/index.md), which the
      *> program writes first. A portion without an end indicator is
      *> sent, and the device has no output. After PURGE a second
      *> message is sent with EMI, and the device holds that one alone.
      *> The row is ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR7DEV.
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
       01  M1 PIC X(2) VALUE "HE".
       01  M2 PIC X(2) VALUE "XY".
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
           MOVE 2 TO TL
           SEND OUT-CD FROM M1
           DISPLAY "AFTER PORTION"
           PERFORM SHOW-DEV THRU SHOW-DEV-EXIT
           PURGE OUT-CD
           SEND OUT-CD FROM M2 WITH EMI
           DISPLAY "AFTER PURGE AND EMI"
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
