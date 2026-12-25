      *>--- conformance-case
      *> id: archaic-2002-move-figurative-numeric-control
      *> rules: [2002-GR-14.8.24.3-5, 2014-GR-14.9.24.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of archaic-2002-move-figurative-numeric: the
      *> program without the archaic element, which has the place
      *> marked.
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
