      *>--- conformance-case
      *> id: g85-file-status-three-characters-control
      *> rules: [2002-SR-12.3.4.7.2-2, 1985-SR-VII.2.5.3-2,
      *>    2014-SR-12.4.4.7.2-2, SR-12.4.5.8.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g85-file-status-three-characters and of
      *> file-status-one-character: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTATABK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATABK.DAT"
               FILE STATUS IS FS-GOOD.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 R1-A PIC X(2).
           05 FILLER PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS-GOOD PIC XX.
       01  FS-BAD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
