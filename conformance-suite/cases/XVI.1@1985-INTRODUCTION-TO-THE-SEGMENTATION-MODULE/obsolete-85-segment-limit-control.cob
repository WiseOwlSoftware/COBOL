      *>--- conformance-case
      *> id: obsolete-85-segment-limit-control
      *> rules: [1985-GR-XVI.1.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-segment-limit: the program without
      *> the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
<<         SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
