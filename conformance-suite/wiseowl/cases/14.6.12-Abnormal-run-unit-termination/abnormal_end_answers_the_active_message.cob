      *>--- conformance-case
      *> id: abnormal_end_answers_the_active_message
      *> rules: [GR-14.6.12-p3]
      *> accept: {from: 2023}
      *> files: [abnormal-end-answers-the-active-message-server.cbl]
      *> servers: {Ender: abnormal-end-answers-the-active-message-server.cbl}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.12: "an implicit SEND statement of the form 'SEND
      *> TO data-name FROM temp RAISING EXCEPTION
      *> EC-MCS-ABNORMAL-TERMINATION' is executed for each such
      *> message", temp being "a temporary data item that is the size
      *> of the receiving data item in the associated RECEIVE statement
      *> for that message-tag". The server run unit receives the
      *> message and meets a fatal condition without a reply. The
      *> RECEIVE of the requestor then meets
      *> EC-MCS-ABNORMAL-TERMINATION and takes 8 positions; WiseOwl
      *> COBOL's choice is that they are spaces. The harness starts the
      *> server, because the text does not say how a server run unit is
      *> started ("dependent on the capability of a processor to allow
      *> run units to communicate with each other", A.3 4)). The row is
      *> ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       >>TURN EC-MCS-ABNORMAL-TERMINATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABNREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG      PIC X(8) VALUE "ACCT-042".
       01  TG       USAGE MESSAGE-TAG.
       01  BUF      PIC X(8) VALUE "--------".
       01  BUF-LEN  PIC 9(4) VALUE ZERO.
       PROCEDURE DIVISION.
       M1.
           SEND TO "ENDER" FROM MSG RETURNING TG
           END-SEND
           DISPLAY "SENT"
           RECEIVE TG GIVING BUF BUF-LEN
               ON EXCEPTION
                   DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION
                   DISPLAY "REPLIED"
           END-RECEIVE
           DISPLAY "[" BUF "] " BUF-LEN
           STOP RUN.
