      *>--- conformance-case
      *> id: record-description-before-its-file-description-85-control
      *> rules: [1985-SR-IV.6.3.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> record-description-before-its-file-description-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECFIRST-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RECFIRST-C.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
