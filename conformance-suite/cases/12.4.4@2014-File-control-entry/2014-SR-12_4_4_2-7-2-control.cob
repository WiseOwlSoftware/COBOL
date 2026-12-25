      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-7-2-control
      *> rules: [2014-SR-12.4.4.2-7, 2002-SR-12.3.4.2-7, SR-12.4.5.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_2-7-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7NATK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN USING WS-N
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(12).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 WS-N PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
