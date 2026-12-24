      *>--- conformance-case
      *> id: 2014-SR-12_4_4_7_2-1-control
      *> rules: [2014-SR-12.4.4.7.2-1, 2014-FMT-12.4.4.7.1,
      *>    2014-SR-12.4.4.12.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_7_2-1:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSSUBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 T.
          05 ST PIC XX OCCURS 3.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
           STOP RUN.
