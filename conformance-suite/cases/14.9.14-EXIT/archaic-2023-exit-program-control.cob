      *>--- conformance-case
      *> id: archaic-2023-exit-program-control
      *> rules: [FMT-14.9.14.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of archaic-2023-exit-program: the program without
      *> the archaic element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CONTINUE.
           DISPLAY "OK".
           STOP RUN.
