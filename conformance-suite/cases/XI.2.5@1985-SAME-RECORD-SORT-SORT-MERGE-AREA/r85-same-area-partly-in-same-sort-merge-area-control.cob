      *>--- conformance-case
      *> id: r85-same-area-partly-in-same-sort-merge-area-control
      *> rules: [1985-SR-XI.2.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-same-area-partly-in-same-sort-merge-area: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G02C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R7ESMA1".
           SELECT F2 ASSIGN TO "R7ESMA2".
           SELECT S1 ASSIGN TO "R7ESMAS".
       I-O-CONTROL.
           SAME AREA F1 F2
           SAME SORT-MERGE AREA F1 F2 S1.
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
