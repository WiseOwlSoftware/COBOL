      *>--- conformance-case
      *> id: obsolete-2023-varying-control
      *> rules: [GR-13.18.64.1-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2023-varying: the program without the
      *> obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9 VALUE 1.
<<         05  M PIC 9 OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
