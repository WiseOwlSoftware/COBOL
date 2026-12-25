      *>--- conformance-case
      *> id: pb452-set-content-numeric-edited-control
      *> rules: [SR-14.9.39.3-31, GR-14.9.39.4-32, GR-14.9.39.4-36,
      *>    2014-SR-14.9.35.2-31]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb452-set-content-numeric-edited: identifier-14 is a
      *> numeric data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452NUMERICEDITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EDITED PIC 9(6)V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-EDITED TO FARTHEST-FROM-ZERO
           DISPLAY "DONE"
           STOP RUN.
