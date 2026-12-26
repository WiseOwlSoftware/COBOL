      *>--- conformance-case
      *> id: sort-file-entry-with-file-status-85-control
      *> rules: [1985-SR-XI.2.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sort-file-entry-with-file-status-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203SFSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "m12sfs.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
