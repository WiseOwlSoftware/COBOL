      *>--- conformance-case
      *> id: receive_continue_seconds_2023
      *> rules: [GR-14.9.31.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.31.4 GR2: "If the CONTINUE phrase is specified, the
      *> RECEIVE statement execution is completed either when the
      *> message or an exception is returned from the MCS or when the
      *> CONTINUE parameters are completed. In the latter case, the
      *> content of identifier-1 will be all space characters and the
      *> RECEIVE statement is assumed to be successful."
      *> No requestor sends a message. So the statement is completed by
      *> an exception, as an implementation may give where the run unit
      *> is no server, or after one second, successful and with spaces.
      *> Fails if the statement waits on, or if it is successful and
      *> BUF keeps its content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVSECS23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RT  USAGE MESSAGE-TAG.
       01  BUF PIC X(8) VALUE "UNTOUCHD".
       01  LEN PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RT TO NULL.
           RECEIVE FROM RT GIVING BUF LEN
               CONTINUE AFTER 1 SECONDS
               ON EXCEPTION
                   DISPLAY "SPACES OR EXCEPTION"
               NOT ON EXCEPTION
                   IF BUF = SPACES
                       DISPLAY "SPACES OR EXCEPTION"
                   ELSE
                       DISPLAY "SUCCESSFUL WITHOUT SPACES"
                   END-IF
           END-RECEIVE.
           DISPLAY "RECEIVE COMPLETED".
           STOP RUN.
