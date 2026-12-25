      *>--- conformance-case
      *> id: initialize-index-item-control
      *> rules: [2002-SR-14.8.19.2-1, 2014-SR-14.9.19.2-1,
      *>    SR-14.9.20.3-1, 1985-SR-VI.6.17.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> initialize-index-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITIDX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE N.
           DISPLAY "OK".
           STOP RUN.
