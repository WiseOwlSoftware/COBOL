      *>--- conformance-case
      *> id: exit-program-in-a-method-division-ok
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-program-in-a-method-division:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGMN-C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM EXPGMN-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGMM-C.
       PROCEDURE DIVISION.
       M-MAIN.
<<         EXIT PROGRAM.
       END PROGRAM EXPGMM-C.
