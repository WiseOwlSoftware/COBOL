      *>--- conformance-case
      *> id: usage_message_tag_item_without_condition_name
      *> rules: [SR-13.18.60.3-11]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR11: "An elementary data item of class
      *> index, message-tag, object, or pointer shall not be a
      *> conditional variable."
      *> The control of usage-condition-name-on-message-tag: the same
      *> program with the violation removed (no condition-name follows
      *> the item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C033.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
