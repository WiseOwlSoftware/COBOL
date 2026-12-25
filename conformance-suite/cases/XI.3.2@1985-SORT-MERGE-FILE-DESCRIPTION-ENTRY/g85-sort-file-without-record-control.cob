      *>--- conformance-case
      *> id: g85-sort-file-without-record-control
      *> rules: [1985-SR-XI.3.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of g85-sort-file-without-record:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTREFKBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CONTROL".
           STOP RUN.
