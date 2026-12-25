      *>--- conformance-case
      *> id: archaic-2002-call-on-overflow-control
      *> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of archaic-2002-call-on-overflow: the program
      *> without the archaic element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         CALL "NONE" ON EXCEPTION DISPLAY "O" END-CALL.
