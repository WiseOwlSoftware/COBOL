      *> The second run unit of w85_pb7146_pin_stop_run_purges_messages,
      *> started by its servers field before the test runs. It receives
      *> the first 4 characters of Q1's 10-character message (a portion:
      *> the end key is 0 and the message is partly received), tells the
      *> test so with the complete message TOOK on Q2, releases the
      *> portion XYZ to Q3 with no EMI or EGI, and ends with STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PSRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF       PIC X(4).
       01  TOOK-MSG  PIC X(4) VALUE "TOOK".
       01  PART-MSG  PIC X(3) VALUE "XYZ".
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       CD  COUT2 FOR OUTPUT
           DESTINATION COUNT IS O2-COUNT
           TEXT LENGTH IS O2-LEN
           STATUS KEY IS O2-STAT
           ERROR KEY IS O2-ERR
           SYMBOLIC DESTINATION IS O2-DEST.
       CD  COUT3 FOR OUTPUT
           DESTINATION COUNT IS O3-COUNT
           TEXT LENGTH IS O3-LEN
           STATUS KEY IS O3-STAT
           ERROR KEY IS O3-ERR
           SYMBOLIC DESTINATION IS O3-DEST.
       PROCEDURE DIVISION.
       P0.
           MOVE "Q1" TO IN-Q.
           RECEIVE CIN MESSAGE INTO BUF.
           DISPLAY "RECEIVED " BUF " END KEY " IN-END
               " STATUS " IN-STAT.
           MOVE 1 TO O2-COUNT.
           MOVE "D2" TO O2-DEST.
           MOVE 4 TO O2-LEN.
           SEND COUT2 FROM TOOK-MSG WITH EMI.
           DISPLAY "SENT TOOK STATUS " O2-STAT.
           MOVE 1 TO O3-COUNT.
           MOVE "D3" TO O3-DEST.
           MOVE 3 TO O3-LEN.
           SEND COUT3 FROM PART-MSG.
           DISPLAY "SENT PORTION STATUS " O3-STAT.
           STOP RUN.
