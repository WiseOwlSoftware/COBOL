      *>--- conformance-case
      *> id: obsolete-85-go-to-without-name-control
      *> rules: [1985-GR-VI.6.15.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-go-to-without-name: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         GO TO MAIN-P.
