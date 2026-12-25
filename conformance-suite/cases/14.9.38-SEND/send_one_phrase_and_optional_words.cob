      *>--- conformance-case
      *> id: send_one_phrase_and_optional_words
      *> rules: [FMT-14.9.38.2, GR-14.9.38.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.2: the brackets with choice indicators round the
      *> exception phrases of both formats let each stand alone; ON is an
      *> optional word, and so is EXCEPTION after LAST. §2023:14.9.38.4
      *> GR3 a), GR5 and GR7: T is NULL and names no requestor, and no
      *> message server of the name is running, so each SEND is
      *> unsuccessful: ON EXCEPTION is taken, and NOT ON EXCEPTION is
      *> not. A SEND without ON EXCEPTION, to a tag or to a server, is
      *> followed by the next statement and shows nothing (GR3 b).
      *> Fails if one of these forms is refused, if the NOT phrase of an
      *> unsuccessful SEND is executed, or if such a SEND ends the run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDOPTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 U USAGE MESSAGE-TAG.
       01 R PIC X(6) VALUE "ANSWER".
       PROCEDURE DIVISION.
       M-P.
           SET T TO NULL
           SEND T FROM R RAISING LAST
               ON EXCEPTION DISPLAY "LAST: NOT SENT"
           END-SEND
           SEND T FROM R
               EXCEPTION DISPLAY "BARE: NOT SENT"
               NOT EXCEPTION DISPLAY "BARE: SENT"
           END-SEND
           SEND T FROM R
               NOT EXCEPTION DISPLAY "NOT ALONE: SENT"
           END-SEND
           SEND "NO-SUCH-SERVER-25" FROM R RETURNING U
               EXCEPTION DISPLAY "SERVER: NOT SENT"
           END-SEND
           SEND "NO-SUCH-SERVER-25" FROM R RETURNING U
               NOT ON EXCEPTION DISPLAY "SERVER: SENT"
           END-SEND
           DISPLAY "DONE"
           STOP RUN.
