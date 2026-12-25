      *>--- conformance-case
      *> id: move-space-to-numeric
      *> rules: [2002-SR-14.8.24.2-5, 2014-SR-14.9.24.2-5,
      *>    SR-14.9.25.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-space-to-numeric-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE SPACE TO N.
           DISPLAY "DONE".
           STOP RUN.
