      *>--- conformance-case
      *> id: suite23-flag-02-inside-a-statement-control
      *> rules: [SR-7.3.14.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of suite23-flag-02-inside-a-statement:
      *> the same program without the violation. It marks a line that
      *> holds the same element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FL02K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X
       >>FLAG-02 OFF
           VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
       >>FLAG-02 OFF
           DISPLAY "B"
<<     >>FLAG-02 OFF
           DISPLAY "C"
               "D"
           STOP RUN.
