      *>--- conformance-case
      *> id: obsolete-2014-arithmetic-standard-control
      *> rules: [2014-GR-11.9.4.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2014-arithmetic-standard: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       OPTIONS.
<<         ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
