      *>--- conformance-case
      *> id: obsolete-85-alter-control
      *> rules: [1985-GR-VI.6.7.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-alter: the program without the
      *> obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE 1 TO N.
       SWITCH-P.
           GO TO OLD-P.
       OLD-P.
           DISPLAY "OLD".
           STOP RUN.
       NEW-P.
           DISPLAY "NEW".
           STOP RUN.
