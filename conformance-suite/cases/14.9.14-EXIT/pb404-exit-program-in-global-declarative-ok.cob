      *>--- conformance-case
      *> id: pb404-exit-program-in-global-declarative-ok
      *> rules: [1985-SR-X.5.4.3-2, 2002-SR-14.8.13.2-2,
      *>    2014-SR-14.9.13.2-2, SR-14.9.14.3-2]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of pb404-exit-program-in-global-declarative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB404-C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-PARA.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
