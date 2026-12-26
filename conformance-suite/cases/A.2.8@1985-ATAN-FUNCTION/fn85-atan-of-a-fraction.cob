      *>--- conformance-case
      *> id: fn85-atan-of-a-fraction
      *> rules: [1989-AR-A.2.8.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.8.3 AR1: "Argument-1 must be class numeric." Nothing
      *> asks for an integer: the arctangent of 0.5 is 0.463647...,
      *> which rounds to 0.4636, and that of -0.5 is -0.4636. The
      *> arctangent of the integer part, 0, would show 0.0000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7ATANF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-HALF PIC 9V9 VALUE 0.5.
       01  W-R    PIC -9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED = FUNCTION ATAN (W-HALF).
           DISPLAY "ITEM    " W-R.
           COMPUTE W-R ROUNDED = FUNCTION ATAN (-0.5).
           DISPLAY "LITERAL " W-R.
           STOP RUN.
