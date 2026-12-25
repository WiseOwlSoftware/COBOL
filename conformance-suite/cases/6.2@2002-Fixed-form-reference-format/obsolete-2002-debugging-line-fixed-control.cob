      *>--- conformance-case
      *> id: obsolete-2002-debugging-line-fixed-control
      *> rules: [2002-GR-6.2.7-p3, 2002-SR-6.1.2.1-8]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2002-debugging-line-fixed: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "OK".
           STOP RUN.
