      *>--- conformance-case
      *> id: level-indicator-in-area-b-85-control
      *> rules: [1985-SR-IV.7.4-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of level-indicator-in-area-b-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDAREAB-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FDAREAB-C.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
