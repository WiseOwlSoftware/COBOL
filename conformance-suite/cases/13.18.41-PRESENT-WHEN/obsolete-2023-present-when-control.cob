      *>--- conformance-case
      *> id: obsolete-2023-present-when-control
      *> rules: [GR-13.18.41.1-2, FMT-13.16.2]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2023-present-when: the program without
      *> the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9 VALUE 1.
<<         05  M PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
