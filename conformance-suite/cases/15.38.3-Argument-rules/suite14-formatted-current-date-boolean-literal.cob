      *>--- conformance-case
      *> id: suite14-formatted-current-date-boolean-literal
      *> rules: [2014-AR-15.34.2-1, AR-15.38.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.34.2 AR1: "Argument-1 shall be a national or
      *> alphanumeric literal."
      *> Argument-1 is a boolean literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W179HW05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-CURRENT-DATE(B"10") TO T
           STOP RUN.
