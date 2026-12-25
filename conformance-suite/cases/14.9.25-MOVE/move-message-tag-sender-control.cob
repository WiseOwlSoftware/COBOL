      *>--- conformance-case
      *> id: move-message-tag-sender-control
      *> rules: [SR-14.9.25.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The control of
      *> move-message-tag-sender:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVTAG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 USAGE MESSAGE-TAG.
       01 S2 PIC X(8) VALUE "ABCD".
       01 X PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE S2 TO X.
           DISPLAY "DONE".
           STOP RUN.
