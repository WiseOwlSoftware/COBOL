      *>--- conformance-case
      *> id: r85-same-sort-merge-area-no-sort-file-control
      *> rules: [1985-GR-XI.2.5.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-same-sort-merge-area-no-sort-file: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G03C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R7ESMA1".
           SELECT F2 ASSIGN TO "R7ESMA2".
           SELECT S1 ASSIGN TO "R7ESMAS".
       I-O-CONTROL.
           SAME SORT-MERGE AREA FOR F1 S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       SD  S1.
       01  S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
