      *>--- conformance-case
      *> id: obsolete-85-all-literal-numeric-control
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-all-literal-numeric: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE "1212" TO N.
           DISPLAY R.
           STOP RUN.
