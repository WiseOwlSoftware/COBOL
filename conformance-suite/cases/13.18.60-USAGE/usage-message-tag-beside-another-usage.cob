      *>--- conformance-case
      *> id: usage-message-tag-beside-another-usage
      *> rules: [SR-13.18.60.3-21]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: usage_message_tag_alone
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR21: "If MESSAGE-TAG is specified, no other
      *> usage clauses shall be specified in the data description
      *> entry."
      *> A USAGE DISPLAY clause is written beside USAGE MESSAGE-TAG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U009.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  M USAGE MESSAGE-TAG USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
