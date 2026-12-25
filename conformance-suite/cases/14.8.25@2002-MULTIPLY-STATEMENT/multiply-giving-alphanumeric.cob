      *>--- conformance-case
      *> id: multiply-giving-alphanumeric
      *> rules: [2002-SR-14.8.25.2-2, 2014-SR-14.9.25.2-2,
      *>    SR-14.9.26.3-2, 1985-SR-VI.6.20.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: multiply-giving-alphanumeric-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MULTIPLY 2 BY 3 GIVING X.
           DISPLAY "DONE".
           STOP RUN.
