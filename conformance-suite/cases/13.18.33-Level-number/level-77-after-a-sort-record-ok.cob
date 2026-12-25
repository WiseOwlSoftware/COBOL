      *>--- conformance-case
      *> id: level-77-after-a-sort-record-ok
      *> rules: [2002-SR-13.16.31.2-2, 2014-SR-13.18.33.2-2,
      *>    SR-13.18.33.3-2, 1985-SR-VI.5.7.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of level-77-after-a-sort-record:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV77SD-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "LV77SD-C.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC PIC X(10).
       01  S-BAD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
