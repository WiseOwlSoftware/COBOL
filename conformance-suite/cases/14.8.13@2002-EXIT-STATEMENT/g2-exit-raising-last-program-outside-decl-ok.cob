      *>--- conformance-case
      *> id: g2-exit-raising-last-program-outside-decl-ok
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6,
      *>    SR-14.9.14.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-exit-raising-last-program-outside-decl:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN61-C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D1-P.
<<         EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M-S SECTION.
       MAIN.
           DISPLAY "X".
           STOP RUN.
       END PROGRAM G2EXN61-C.
