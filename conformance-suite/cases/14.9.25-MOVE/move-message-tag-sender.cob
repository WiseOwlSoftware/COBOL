      *>--- conformance-case
      *> id: move-message-tag-sender
      *> rules: [SR-14.9.25.3-1]
      *> requires: [A.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move-message-tag-sender-control
      *>---
      *> The leg of §2023:14.9.25.3 SR1: identifier-1 is of class
      *> message-tag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 USAGE MESSAGE-TAG.
       01 S2 PIC X(8) VALUE "ABCD".
       01 X PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE S1 TO X.
           DISPLAY "DONE".
           STOP RUN.
