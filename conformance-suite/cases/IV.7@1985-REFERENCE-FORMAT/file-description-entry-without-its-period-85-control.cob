      *>--- conformance-case
      *> id: file-description-entry-without-its-period-85-control
      *> rules: [1985-SR-IV.7.4-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of file-description-entry-without-its-period-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDNOPER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdnoper.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD CONTAINS 4 CHARACTERS.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PERIOD".
           STOP RUN.
