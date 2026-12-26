      *>--- conformance-case
      *> id: fn85-numval-c-nine-and-nine-digits
      *> rules: [1989-AR-A.2.30.3-3]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.30.3 AR3: "The total number of digits in argument-1
      *> must not exceed 18." The digits of both sides of the decimal
      *> point count: 9 and 9 here, the most that is allowed. "The
      *> returned value is the numeric value represented by argument-1"
      *> (§1989:A.2.30.4 RV1) and has 18 digits (RV2), so no digit is
      *> lost; a value held in binary floating point loses the last ones.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7NVC99.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-DEC   PIC 9(9)V9(9).
       01  W-DEC-E PIC 9(9).9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-DEC =
               FUNCTION NUMVAL-C ("$123,456,789.987654321").
           MOVE W-DEC TO W-DEC-E.
           DISPLAY W-DEC-E.
           STOP RUN.
