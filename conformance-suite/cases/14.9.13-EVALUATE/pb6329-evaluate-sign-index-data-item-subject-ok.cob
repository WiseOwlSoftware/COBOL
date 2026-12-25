      *>--- conformance-case
      *> id: pb6329-evaluate-sign-index-data-item-subject-ok
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb6329-evaluate-sign-index-data-item-subject:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329IX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX PIC S9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE IDX WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
