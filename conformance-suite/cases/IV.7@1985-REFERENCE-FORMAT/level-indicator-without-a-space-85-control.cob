      *>--- conformance-case
      *> id: level-indicator-without-a-space-85-control
      *> rules: [1985-SR-IV.7.4-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of level-indicator-without-a-space-85: a space
      *> stands between the level indicator and the file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDJOINC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdjoinf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SPACE".
           STOP RUN.
