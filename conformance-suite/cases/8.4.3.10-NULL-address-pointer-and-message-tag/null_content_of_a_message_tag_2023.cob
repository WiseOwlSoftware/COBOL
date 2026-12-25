      *>--- conformance-case
      *> id: null_content_of_a_message_tag_2023
      *> rules: [SR-8.4.3.10.3-1, GR-8.4.3.10.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.10.3 SR1b: with a message tag, NULL is the
      *> sending operand of an INITIALIZE or a SET statement or
      *> stands in a message-tag relation condition: one line for
      *> each.
      *> §2023:8.4.3.10.4 GR4: the null content is a value "that is
      *> guaranteed not to represent a message server or message
      *> requestor". So the tag NULL identifies no requestor, and a
      *> SEND to it is unsuccessful (§2023:14.9.38.4 GR7) and takes
      *> its ON EXCEPTION phrase (GR3a).
      *> Fails if a use of NULL is refused, or if the SEND finds a
      *> requestor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULTAG23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T USAGE MESSAGE-TAG.
       01  ANSWER PIC X(6) VALUE "ANSWER".
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE T REPLACING MESSAGE-TAG DATA BY NULL
           IF T = NULL DISPLAY "INITIALIZE" END-IF
           SET T TO NULL
           IF NULL = T DISPLAY "SET" END-IF
           SEND TO T FROM ANSWER
               ON EXCEPTION DISPLAY "NO REQUESTOR"
               NOT ON EXCEPTION DISPLAY "SENT"
           END-SEND
           STOP RUN.
