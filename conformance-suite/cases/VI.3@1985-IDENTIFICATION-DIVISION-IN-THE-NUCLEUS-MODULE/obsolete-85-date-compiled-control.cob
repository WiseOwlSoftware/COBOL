      *>--- conformance-case
      *> id: obsolete-85-date-compiled-control
      *> rules: [1985-GR-VI.3.2-p2, 1985-SR-IV.4.2.2.4-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-date-compiled: the program without
      *> the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
<<     ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
