      *>--- conformance-case
      *> id: suite14-day-to-yyyyddd-noninteger
      *> rules: [2002-AR-15.20.2-1, 2014-AR-15.22.2-1, AR-15.25.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.22.2 AR1: "Argument-1 shall be a positive integer less
      *> than 100000."
      *> Argument-1 is an item with a decimal place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1E9WBXJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(5)V9 VALUE 24001.5.
       01 N PIC 9(7).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION DAY-TO-YYYYDDD(D)
           STOP RUN.
