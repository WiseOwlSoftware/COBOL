      *>--- conformance-case
      *> id: move-index-item-sender
      *> rules: [2002-SR-14.8.24.2-1, 2014-SR-14.9.24.2-1,
      *>    SR-14.9.25.3-1, 1985-SR-VI.6.19.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: move-index-item-sender-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE N TO IDX.
           DISPLAY "DONE".
           STOP RUN.
