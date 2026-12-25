      *>--- conformance-case
      *> id: obsolete-2002-debugging-mode-control
      *> rules: [2002-GR-12.2.4.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2002-debugging-mode: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
<<         SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
