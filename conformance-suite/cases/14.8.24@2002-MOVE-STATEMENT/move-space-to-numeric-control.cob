      *>--- conformance-case
      *> id: move-space-to-numeric-control
      *> rules: [2002-SR-14.8.24.2-5, 2014-SR-14.9.24.2-5,
      *>    SR-14.9.25.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-space-to-numeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO N.
           DISPLAY "DONE".
           STOP RUN.
