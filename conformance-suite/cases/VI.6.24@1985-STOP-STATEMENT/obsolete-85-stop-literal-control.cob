      *>--- conformance-case
      *> id: obsolete-85-stop-literal-control
      *> rules: [1985-GR-VI.6.24.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-stop-literal: the program without
      *> the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         DISPLAY "WAIT".
