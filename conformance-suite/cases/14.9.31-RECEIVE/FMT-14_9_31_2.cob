      *>--- conformance-case
      *> id: FMT-14_9_31_2
      *> rules: [FMT-14.9.31.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.31.2 (RECEIVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.31.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           END-IF
           DISPLAY "BOTH PHRASES ACCEPTED"
           STOP RUN.
