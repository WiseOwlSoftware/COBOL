*>--- conformance-case
*> id: smallest-algebraic-function-argument
*> rules: [AR-15.83.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.83.3 AR1: "Argument-1 shall be a data item of category numeric and shall not be an integer function or numeric
      *> function." FUNCTION ABS (N) is such a function, so the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SMALLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3)V99 VALUE 1.
       01 R PIC 9.99.
       PROCEDURE DIVISION.
           MOVE FUNCTION SMALLEST-ALGEBRAIC (FUNCTION ABS (N)) TO R
           DISPLAY R
           STOP RUN.
