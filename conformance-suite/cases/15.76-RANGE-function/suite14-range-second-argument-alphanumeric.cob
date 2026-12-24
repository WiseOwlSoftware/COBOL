      *>--- conformance-case
      *> id: suite14-range-second-argument-alphanumeric
      *> rules: [2002-AR-15.63.2-1, 2014-AR-15.71.2-1, AR-15.76.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.71.2 AR1: "Argument-1 shall be of class numeric."
      *> The second occurrence of argument-1 is an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1MIZS8N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "12".
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION RANGE(1 A)
           STOP RUN.
