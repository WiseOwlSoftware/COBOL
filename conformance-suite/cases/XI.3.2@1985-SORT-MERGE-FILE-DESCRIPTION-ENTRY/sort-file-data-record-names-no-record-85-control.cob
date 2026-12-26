      *>--- conformance-case
      *> id: sort-file-data-record-names-no-record-85-control
      *> rules: [1985-GR-XI.3.2.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sort-file-data-record-names-no-record-85: the
      *> clause names the record of the sort file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21DC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "M21DC.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE
           DATA RECORD IS SORT-REC.
       01  SORT-REC.
           05  SORT-K PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
