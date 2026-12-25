      *>--- conformance-case
      *> id: FMT-14_9_31_2
      *> rules: [FMT-14.9.31.2]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.31.2 (RECEIVE statement): the first two statements
      *> have every phrase, the exception phrases in both orders. The
      *> last three leave out FROM; one has no optional phrase, one
      *> CONTINUE without AFTER and SECONDS and an EXCEPTION phrase
      *> alone, one a NOT EXCEPTION phrase alone, without ON, AFTER and
      *> END-RECEIVE.
      *> No statement is executed, since no message is there to be
      *> received: the program must be translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FROM USAGE MESSAGE-TAG.
       01 WS-MSG PIC X(80).
       01 WS-LEN PIC 9(8).
       01 WS-FLAG PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
              RECEIVE FROM WS-FROM GIVING WS-MSG WS-LEN
                 CONTINUE AFTER 0 SECONDS
                 ON EXCEPTION DISPLAY "EXCEPTION"
                 NOT ON EXCEPTION DISPLAY "RECEIVED"
              END-RECEIVE
              RECEIVE FROM WS-FROM GIVING WS-MSG WS-LEN
                 CONTINUE AFTER MESSAGE RECEIVED
                 NOT ON EXCEPTION DISPLAY "RECEIVED 2"
                 ON EXCEPTION DISPLAY "EXCEPTION 2"
              END-RECEIVE
              RECEIVE WS-FROM GIVING WS-MSG WS-LEN
              RECEIVE WS-FROM GIVING WS-MSG WS-LEN
                 CONTINUE 1
                 EXCEPTION DISPLAY "EXCEPTION 3"
              END-RECEIVE
              RECEIVE WS-FROM GIVING WS-MSG WS-LEN
                 CONTINUE MESSAGE RECEIVED
                 NOT EXCEPTION DISPLAY "RECEIVED 4"
           END-IF
           DISPLAY "BOTH PHRASES ACCEPTED"
           STOP RUN.
