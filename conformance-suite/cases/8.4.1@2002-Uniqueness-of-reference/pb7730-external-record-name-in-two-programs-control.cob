      *>--- conformance-case
      *> id: pb7730-external-record-name-in-two-programs-control
      *> rules: [2002-SR-8.4.1.1-p3, 2014-SR-8.4.1-p3,
      *>    SR-8.4.2.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb7730-external-record-name-in-two-programs:
      *> the external record of the second program has a name of its
      *> own, and the record of the file keeps its content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7730kf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "FFFF" TO R.
           CALL "PB7730KB".
           DISPLAY R.
           CLOSE F.
           STOP RUN.
       END PROGRAM PB7730K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730KB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           MOVE "WWWW" TO S.
           EXIT PROGRAM.
       END PROGRAM PB7730KB.
