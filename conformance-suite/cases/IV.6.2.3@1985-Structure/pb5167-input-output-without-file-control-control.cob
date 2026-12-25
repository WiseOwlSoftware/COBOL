      *>--- conformance-case
      *> id: pb5167-input-output-without-file-control-control
      *> rules: [1985-FMT-IV.6.2.3.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5167-input-output-without-file-control:
      *> the FILE-CONTROL paragraph with an entry stands before the
      *> I-O-CONTROL paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5167SC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5167SC.TMP".
       I-O-CONTROL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FILE-CONTROL".
           STOP RUN.
