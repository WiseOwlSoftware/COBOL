      *>--- conformance-case
      *> id: fd-external-second-record-filler-ok
      *> rules: [2002-SR-13.14.2-7, 2014-SR-13.16.2-7, SR-13.16.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of fd-external-second-record-filler: the second
      *> record description has a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XFD2REC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "xfd2rec.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F-REC-1 PIC X(10).
       01  F-REC-2 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
