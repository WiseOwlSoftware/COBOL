      *>--- conformance-case
      *> id: screen-entry-without-level-number-control
      *> rules: [2002-SR-13.16.31.2-1, 2014-SR-13.18.33.2-1,
      *>    SR-13.18.33.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> The control of screen-entry-without-level-number: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SLVLONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01  SCR.
           05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM W.
<<         05  SCR-G LINE 2 COLUMN 1 PIC X(3) FROM W.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
