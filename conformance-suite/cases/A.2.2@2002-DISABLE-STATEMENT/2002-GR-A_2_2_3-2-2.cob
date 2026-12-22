      *>--- conformance-case
      *> id: 2002-GR-A_2_2_3-2-2
      *> rules: [2002-GR-A.2.2.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.2.3 GR2: the disconnection takes place at once when
      *> the terminal is inactive (the next SEND answers 10), and
      *> DISABLE "will never cause the remaining portion of the message
      *> to be terminated" to or from a terminal. A SEND portion and a
      *> partly received message both survive DISABLE I-O TERMINAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR2DIS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEF-FILE ASSIGN TO "mcs.json".
           SELECT DEV-FILE ASSIGN TO "DESK1.out"
               FILE STATUS IS DEV-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  DEF-FILE.
       01  DEF-REC PIC X(60).
       FD  DEV-FILE.
       01  DEV-REC PIC X.
       WORKING-STORAGE SECTION.
       01  DEV-ST PIC XX.
       01  EOF-FLAG PIC X VALUE "N".
       01  LINE-BUF PIC X(20) VALUE SPACES.
       01  LINE-LEN PIC 99 VALUE 0.
       01  M1 PIC X(5) VALUE "HELLO".
       01  M2 PIC X(5) VALUE "WORLD".
       01  BUF PIC X(5).
       COMMUNICATION SECTION.
       CD  IOCD FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DEF-FILE
           MOVE "{""terminals"":[{""name"":""DESK1"",""messages"":"
               TO DEF-REC
           WRITE DEF-REC
           MOVE "[""ABCDEFGHIJ""]}]}" TO DEF-REC
           WRITE DEF-REC
           CLOSE DEF-FILE
           MOVE "DESK1" TO IO-TERM
           RECEIVE IOCD MESSAGE INTO BUF
           DISPLAY "RCV1 " BUF " " IO-STAT
           MOVE 5 TO IO-LEN
           SEND IOCD FROM M1
           DISPLAY "SEND PART " IO-STAT
           DISABLE I-O TERMINAL IOCD
           DISPLAY "DISABLE   " IO-STAT
           SEND IOCD FROM M2 WITH EMI
           DISPLAY "SEND OFF  " IO-STAT
           ENABLE I-O TERMINAL IOCD
           DISPLAY "ENABLE    " IO-STAT
           MOVE SPACES TO BUF
           RECEIVE IOCD MESSAGE INTO BUF
           DISPLAY "RCV2 " BUF " " IO-STAT
           MOVE 5 TO IO-LEN
           SEND IOCD FROM M2 WITH EMI
           DISPLAY "SEND ON   " IO-STAT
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
