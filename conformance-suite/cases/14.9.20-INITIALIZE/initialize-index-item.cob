      *>--- conformance-case
      *> id: initialize-index-item
      *> rules: [2002-SR-14.8.19.2-1, 2014-SR-14.9.19.2-1,
      *>    SR-14.9.20.3-1, 1985-SR-VI.6.17.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: initialize-index-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE IDX.
           DISPLAY "OK".
           STOP RUN.
