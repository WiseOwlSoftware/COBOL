      *>--- conformance-case
      *> id: 2002-RV-15_6_3-1
      *> rules: [2002-RV-15.6.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.6.3 RV1: for a value that is zero or positive the
      *> equivalent arithmetic expression is (argument-1), for a
      *> negative one (- (argument-1)). ABS of -7 is 7 and of -2.5 is
      *> 2.5; 7 and 0 stay as they are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSNEG.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(5)V9(4).
       01 R-E PIC -(5)9.9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED = FUNCTION ABS (-7)
           MOVE R TO R-E
           DISPLAY "MINUS 7   " R-E
           COMPUTE R ROUNDED = FUNCTION ABS (1.5 - 4)
           MOVE R TO R-E
           DISPLAY "MINUS 2.5 " R-E
           COMPUTE R ROUNDED = FUNCTION ABS (7)
           MOVE R TO R-E
           DISPLAY "PLUS 7    " R-E
           COMPUTE R ROUNDED = FUNCTION ABS (0)
           MOVE R TO R-E
           DISPLAY "ZERO      " R-E
           STOP RUN.
