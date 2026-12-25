      *>--- conformance-case
      *> id: level-number-50-in-a-file-record-85-control
      *> rules: [1985-SR-VI.5.7.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of level-number-50-in-a-file-record-85: the entry
      *> has the level-number 49.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV50FDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "lv50fdf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-1.
               49  F-2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FILE RECORD".
           STOP RUN.
