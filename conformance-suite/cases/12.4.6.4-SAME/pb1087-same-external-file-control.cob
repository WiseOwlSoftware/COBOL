      *>--- conformance-case
      *> id: pb1087-same-external-file-control
      *> rules: [2002-SR-12.3.6.2-3, 2014-SR-12.4.6.2-3, SR-12.4.6.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1087-same-external-file: no file is external.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1087n3-1.dat".
           SELECT F2 ASSIGN TO "pb1087n3-2.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
