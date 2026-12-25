      *>--- conformance-case
      *> id: move-space-to-numeric-edited
      *> rules: [SR-14.9.25.3-5, 2002-SR-14.8.24.2-5,
      *>    2014-SR-14.9.24.2-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-space-to-numeric-edited-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE SPACE TO N.
           DISPLAY "DONE".
           STOP RUN.
