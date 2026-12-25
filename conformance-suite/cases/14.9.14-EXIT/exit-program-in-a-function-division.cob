      *>--- conformance-case
      *> id: exit-program-in-a-function-division
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-program-in-a-function-division-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR7 (§2014:14.9.13.2 SR7, §2002:14.8.13.2 SR7):
      *> an EXIT PROGRAM statement may be specified only in a program
      *> procedure division. This one stands in a function. The control
      *> holds it in a program. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGFM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM EXPGFM.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. EXPGFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       F-MAIN.
           MOVE "A" TO R
<<         EXIT PROGRAM.
       END FUNCTION EXPGFN.
