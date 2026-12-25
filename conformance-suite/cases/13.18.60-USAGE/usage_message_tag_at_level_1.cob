      *>--- conformance-case
      *> id: usage_message_tag_at_level_1
      *> rules: [SR-13.18.60.3-14]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR14: "A USAGE clause with the MESSAGE-TAG,
      *> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or
      *> PROGRAM-POINTER phrase may be specified only for an elementary
      *> data item at level 1 or an elementary data item subordinate to
      *> a type declaration that includes the STRONG phrase."
      *> The control of usage-message-tag-in-group: the same program
      *> with the violation removed (the message tag is an elementary
      *> item at level 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C207.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 G.
           05 F PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
