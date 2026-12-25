      *>--- conformance-case
      *> id: 2002-SR-13_16_32_2-1-ok
      *> rules: [SR-13.18.34.3-2, 2014-SR-13.18.34.2-2,
      *>    2002-SR-13.16.32.2-1, 1985-SR-VII.3.7.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_32_2-1: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C23B8B1868.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS PAGE-LINES-U LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  PAGE-LINES PIC S9(3) VALUE 60.
       01  PAGE-LINES-U PIC 9(3) VALUE 60.
       PROCEDURE DIVISION.
       MAIN-P0.
           OPEN OUTPUT PRT-FILE
           CLOSE PRT-FILE
           DISPLAY "OK"
           STOP RUN.
