      *>--- conformance-case
      *> id: suite14-highest-algebraic-numeric-function
      *> rules: [2014-AR-15.39.2-1, AR-15.43.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.39.2 AR1: "shall not be an integer function or numeric
      *> function"
      *> Argument-1 is SQRT, a numeric function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WX38RRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION HIGHEST-ALGEBRAIC(FUNCTION SQRT(4))
           STOP RUN.
