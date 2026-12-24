      *>--- conformance-case
      *> id: suite14-formatted-current-date-numeric-literal
      *> rules: [2014-AR-15.34.2-1, AR-15.38.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.34.2 AR1: "Argument-1 shall be a national or
      *> alphanumeric literal."
      *> Argument-1 is a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1V7MESN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-CURRENT-DATE(20) TO T
           STOP RUN.
