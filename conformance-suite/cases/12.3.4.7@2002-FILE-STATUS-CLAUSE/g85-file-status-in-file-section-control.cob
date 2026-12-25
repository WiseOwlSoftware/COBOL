      *>--- conformance-case
      *> id: g85-file-status-in-file-section-control
      *> rules: [2002-SR-12.3.4.7.2-2, 1985-SR-VII.2.5.3-2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of g85-file-status-in-file-section:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTATCBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATCBK.DAT"
               FILE STATUS IS FS-GOOD.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 FS-BAD PIC X(2).
           05 FILLER PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS-GOOD PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
