      *>--- conformance-case
      *> id: usage-condition-name-on-message-tag
      *> rules: [SR-13.18.60.3-11]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: usage_message_tag_item_without_condition_name
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR11: "An elementary data item of class
      *> index, message-tag, object, or pointer shall not be a
      *> conditional variable."
      *> The condition-name is associated with a message-tag data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U007.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T USAGE MESSAGE-TAG.
<<         88  T-OK VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
