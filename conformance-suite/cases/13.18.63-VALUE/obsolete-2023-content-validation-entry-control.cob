      *>--- conformance-case
      *> id: obsolete-2023-content-validation-entry-control
      *> rules: [FMT-13.18.63.2, FMT-13.16.2]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2023-content-validation-entry: the
      *> program without the obsolete element, which has the place
      *> marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9 VALUE 1.
<<             88  N-ONE VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
