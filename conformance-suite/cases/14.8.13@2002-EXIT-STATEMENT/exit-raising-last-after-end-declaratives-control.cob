      *>--- conformance-case
      *> id: exit-raising-last-after-end-declaratives-control
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6,
      *>    SR-14.9.14.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-last-after-end-declaratives: the
      *> statement after END DECLARATIVES is CONTINUE, and LAST stands
      *> in the declarative procedure alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7EXAD-C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D1-P.
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M-S SECTION.
       MAIN.
           DISPLAY "X".
           CONTINUE.
           STOP RUN.
       END PROGRAM G7EXAD-C.
