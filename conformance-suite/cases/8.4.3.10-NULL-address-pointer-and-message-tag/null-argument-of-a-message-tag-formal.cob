      *>--- conformance-case
      *> id: null-argument-of-a-message-tag-formal
      *> rules: [SR-8.4.3.10.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: null_argument_of_a_message_tag_formal_control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.10.3 SR1b: "If the class of the associated data
      *> item is message-tag, it may be used only as a sending
      *> operand in an INITIALIZE or a SET statement or in a
      *> message-tag relation condition." The NULL of the marked line
      *> is an argument, and its formal parameter is a message tag.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAGARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           SET W TO NULL
<<         CALL "TAGIN" AS NESTED USING BY CONTENT NULL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAGIN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION USING T.
       MAIN-P.
           IF T = NULL DISPLAY "TAG NULL" END-IF
           GOBACK.
       END PROGRAM TAGIN.
       END PROGRAM TAGARG.
