      *>--- conformance-case
      *> id: move-index-item-sender-control
      *> rules: [2002-SR-14.8.24.2-1, 2014-SR-14.9.24.2-1,
      *>    SR-14.9.25.3-1, 1985-SR-VI.6.19.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-index-item-sender:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVIDX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 9(4) VALUE 1.
       01 M PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N TO M.
           DISPLAY "DONE".
           STOP RUN.
