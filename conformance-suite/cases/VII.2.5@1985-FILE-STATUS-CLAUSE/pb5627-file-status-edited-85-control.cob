      *>--- conformance-case
      *> id: pb5627-file-status-edited-85-control
      *> rules: [1985-SR-VII.2.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5627-file-status-edited-85: the status item
      *> is of the category alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627GK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb850fsae.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 SQ-STATUS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF
           CLOSE SQF
           STOP RUN.
