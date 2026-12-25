      *>--- conformance-case
      *> id: usage_message_tag_alone
      *> rules: [SR-13.18.60.3-21]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR21: "If MESSAGE-TAG is specified, no other
      *> usage clauses shall be specified in the data description
      *> entry."
      *> The control of usage-message-tag-beside-another-usage: the
      *> same program with the violation removed (MESSAGE-TAG is the
      *> only usage clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C027.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
