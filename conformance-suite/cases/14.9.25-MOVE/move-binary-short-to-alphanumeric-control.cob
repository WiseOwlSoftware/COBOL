      *>--- conformance-case
      *> id: move-binary-short-to-alphanumeric-control
      *> rules: [2014-SR-14.9.24.2-8, SR-14.9.25.3-8,
      *>    2002-SR-14.8.24.2-8]
      *> source-format: fixed
      *> requires: [A.3-16]
      *> accept: {from: 2002}
      *>---
      *> The control of
      *> move-binary-short-to-alphanumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVBAS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-SHORT VALUE 1.
       01 X PIC X(8).
       01 N PIC 9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B TO N.
           DISPLAY "DONE".
           STOP RUN.
