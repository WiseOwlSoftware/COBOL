      *>--- conformance-case
      *> id: obsolete-2014-move-quote-numeric-control
      *> rules: [2014-GR-14.9.24.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2014-move-quote-numeric: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         MOVE ZERO TO N.
