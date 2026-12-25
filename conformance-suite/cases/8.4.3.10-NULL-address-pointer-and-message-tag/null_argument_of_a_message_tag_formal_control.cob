      *>--- conformance-case
      *> id: null_argument_of_a_message_tag_formal_control
      *> rules: [SR-8.4.3.10.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of null-argument-of-a-message-tag-formal: the
      *> argument is a message tag that SET made NULL
      *> (§2023:8.4.3.10.3 SR1b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAGARGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           SET W TO NULL
           CALL "TAGINC" AS NESTED USING BY REFERENCE W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TAGINC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION USING T.
       MAIN-P.
           IF T = NULL DISPLAY "TAG NULL" END-IF
           GOBACK.
       END PROGRAM TAGINC.
       END PROGRAM TAGARGC.
