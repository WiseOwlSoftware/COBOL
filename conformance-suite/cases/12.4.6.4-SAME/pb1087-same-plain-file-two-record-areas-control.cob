      *>--- conformance-case
      *> id: pb1087-same-plain-file-two-record-areas-control
      *> rules: [SR-12.4.6.4.3-7, 2014-SR-12.4.6.2-7,
      *>    2002-SR-12.3.6.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1087-same-plain-file-two-record-areas:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N8K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1087N81.dat".
           SELECT F2 ASSIGN TO "PB1087N82.dat".
           SELECT F3 ASSIGN TO "PB1087N83.dat".
           SELECT F4 ASSIGN TO "PB1087N84.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME RECORD AREA FOR F3 F4.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       FD F4.
       01 F4-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
