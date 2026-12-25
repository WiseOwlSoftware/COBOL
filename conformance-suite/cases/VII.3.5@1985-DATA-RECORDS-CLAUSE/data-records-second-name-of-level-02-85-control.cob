      *>--- conformance-case
      *> id: data-records-second-name-of-level-02-85-control
      *> rules: [1985-SR-VII.3.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of data-records-second-name-of-level-02-85: both
      *> data-names are those of records of the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607DRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M607DRC.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 DATA RECORDS ARE F1-REC F1-REC-2.
       01  F1-REC.
           02  F1-FLD PIC X(5).
       01  F1-REC-2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
