      *>--- conformance-case
      *> id: class_condition_beside_a_message_tag_control
      *> rules: [SR-8.8.4.4.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.3 SR1: "Identifier-1 shall not reference a data
      *> item of class index, message-tag, object, or pointer, nor a
      *> strongly-typed group, nor a variable-length group." The
      *> control of class-condition-on-a-message-tag: the item of the
      *> condition is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CLTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG USAGE MESSAGE-TAG.
       01  X PIC X(3) VALUE "012".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS NUMERIC DISPLAY "NUMERIC" END-IF
           STOP RUN.
