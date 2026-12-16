      *>--- conformance-case
      *> id: suite02-reserved-word-user-word-control
      *> rules: [SR-8.3.2.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-reserved-word-user-word-flagged: the
      *> program with a data-name that is no reserved word at either
      *> edition. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2RSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  UNLOCK-FLAG PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
