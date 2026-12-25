      *>--- conformance-case
      *> id: c13n2-renames-over-message-tag-ok
      *> rules: [SR-13.18.45.3-8]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The control of c13n2-renames-over-message-tag: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2A852E66F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 S1 PIC X(8).
          05 M  USAGE MESSAGE-TAG.
          05 S2 PIC X(8).
       01 R2 TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
