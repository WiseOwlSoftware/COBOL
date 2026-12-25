      *>--- conformance-case
      *> id: exit-program-in-a-function-division-ok
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-program-in-a-function-division:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGFM-C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM EXPGFM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGFN-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       F-MAIN.
           MOVE "A" TO R
<<         EXIT PROGRAM.
       END PROGRAM EXPGFN-C.
