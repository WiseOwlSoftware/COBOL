      *>--- conformance-case
      *> id: archaic-2002-word-continuation-control
      *> rules: [2002-SR-6.2.4-p2, 2014-SR-6.3.4-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of archaic-2002-word-continuation: the program
      *> without the archaic element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNTER PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY
<<         WS-COUNTER.
           STOP RUN.
