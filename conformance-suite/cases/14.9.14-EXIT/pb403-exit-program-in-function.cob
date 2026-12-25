      *>--- conformance-case
      *> id: pb403-exit-program-in-function
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb403-exit-program-in-function-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR7 (§2002:14.8.13.2 SR7): "An EXIT PROGRAM
      *> statement may be specified only in a program procedure
      *> division." This one stands in a function. The control writes
      *> EXIT FUNCTION. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UXSR07.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R-VAL   PIC 9(4).
       PROCEDURE DIVISION RETURNING R-VAL.
       F-MAIN.
           MOVE 14 TO R-VAL.
<<         EXIT PROGRAM.
       END FUNCTION UXSR07.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB403NEG3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UXSR07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UXSR07 TO WS-X.
           IF WS-X = 14 DISPLAY "X IS 14".
           STOP RUN.
       END PROGRAM PB403NEG3.
