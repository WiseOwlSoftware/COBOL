      *>--- conformance-case
      *> id: send-response-to-a-null-tag
      *> rules: [GR-14.9.38.4-3, GR-14.9.38.4-7, GR-14.9.38.1-p1,
      *>    FMT-14.9.38.2]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.4 GR7: "Data-name-2 shall contain a message tag
      *> that identifies a requestor run unit that was received by the
      *> current run unit via a RECEIVE statement". When it does not, an
      *> exception condition is raised "and the execution of the SEND
      *> statement is unsuccessful". GR3 a: the ON EXCEPTION phrase is
      *> executed.
      *> MTAG is null, so it identifies no run unit. The name of the
      *> condition is not displayed: GR7 writes EC-MCS-NO-RECEIVER, which
      *> Table 13 does not have.
      *> Fails if the NOT ON EXCEPTION phrase is executed, or neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KSN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MTAG      USAGE MESSAGE-TAG.
       01  REPLY-REC PIC X(8) VALUE "ANSWER".
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-ALL CHECKING ON
           SET MTAG TO NULL.
           SEND TO MTAG FROM REPLY-REC
               ON EXCEPTION DISPLAY "NOT SENT"
               NOT ON EXCEPTION DISPLAY "SENT"
           END-SEND.
           STOP RUN.
