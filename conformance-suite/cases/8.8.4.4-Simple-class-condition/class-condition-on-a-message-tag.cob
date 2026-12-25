      *>--- conformance-case
      *> id: class-condition-on-a-message-tag
      *> rules: [SR-8.8.4.4.3-1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "the item of a
      *>    class condition is not of class message-tag"}
      *> control: class_condition_beside_a_message_tag_control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.3 SR1: "Identifier-1 shall not reference a data
      *> item of class index, message-tag, object, or pointer, nor a
      *> strongly-typed group, nor a variable-length group." TAG is of
      *> class message-tag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CLTT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG USAGE MESSAGE-TAG.
       01  X PIC X(3) VALUE "012".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF TAG IS NUMERIC DISPLAY "NUMERIC" END-IF
           STOP RUN.
