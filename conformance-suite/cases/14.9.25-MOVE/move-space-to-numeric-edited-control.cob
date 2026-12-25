      *>--- conformance-case
      *> id: move-space-to-numeric-edited-control
      *> rules: [SR-14.9.25.3-5, 2002-SR-14.8.24.2-5,
      *>    2014-SR-14.9.24.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-space-to-numeric-edited:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO N.
           DISPLAY "DONE".
           STOP RUN.
