      *>--- conformance-case
      *> id: message-tag-refused-move-receiver
      *> rules: [SR-14.9.25.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move-message-tag-sender-control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR1: "The class of identifier-1 or
      *> identifier-2 shall not be index, message-tag, object, or
      *> pointer."
      *> T, the receiving item, is of class message-tag. Fails if only
      *> the class of the sending item is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVTAGRCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE N TO T
           STOP RUN.
       END PROGRAM MVTAGRCV.
