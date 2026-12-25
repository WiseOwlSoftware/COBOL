      *>--- conformance-case
      *> id: usage-message-tag-in-group
      *> rules: [SR-13.18.60.3-14]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: usage_message_tag_at_level_1
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR14: "A USAGE clause with the MESSAGE-TAG,
      *> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or
      *> PROGRAM-POINTER phrase may be specified only for an elementary
      *> data item at level 1 or an elementary data item subordinate to
      *> a type declaration that includes the STRONG phrase."
      *> M has a MESSAGE-TAG phrase and is subordinate to a group that
      *> is no type declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N010.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
<<         05 M USAGE MESSAGE-TAG.
           05 F PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
