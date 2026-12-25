      *>--- conformance-case
      *> id: send_response_raising
      *> rules: [FMT-14.9.38.2]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Fails if a RAISING phrase of the response format is refused.
      *> §2023:14.9.38.2 format 2: SEND TO data-name-2 FROM identifier-1
      *> RAISING EXCEPTION exception-name-1, or RAISING LAST EXCEPTION.
      *> §2023:14.9.38.4 GR7 and GR3 a): the tag T is NULL and
      *> identifies no requestor run unit, so each SEND is unsuccessful
      *> and takes its ON EXCEPTION phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDRAIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 R PIC X(6) VALUE "ANSWER".
       PROCEDURE DIVISION.
       M-P.
           SET T TO NULL
           SEND TO T FROM R RAISING EXCEPTION EC-DATA-NOT-FINITE
               ON EXCEPTION DISPLAY "NAMED: NOT SENT"
               NOT ON EXCEPTION DISPLAY "NAMED: SENT"
           END-SEND
           SEND T FROM R RAISING LAST EXCEPTION
               NOT ON EXCEPTION DISPLAY "LAST: SENT"
               ON EXCEPTION DISPLAY "LAST: NOT SENT"
           END-SEND
           STOP RUN.
