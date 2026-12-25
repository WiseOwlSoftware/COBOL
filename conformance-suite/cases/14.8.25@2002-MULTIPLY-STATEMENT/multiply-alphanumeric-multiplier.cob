      *>--- conformance-case
      *> id: multiply-alphanumeric-multiplier
      *> rules: [2002-SR-14.8.25.2-1, 2014-SR-14.9.25.2-1,
      *>    SR-14.9.26.3-1, 1985-SR-VI.6.20.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: multiply-alphanumeric-multiplier-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "2".
       01 N PIC 9 VALUE 2.
       01 M PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MULTIPLY X BY M.
           DISPLAY "DONE".
           STOP RUN.
