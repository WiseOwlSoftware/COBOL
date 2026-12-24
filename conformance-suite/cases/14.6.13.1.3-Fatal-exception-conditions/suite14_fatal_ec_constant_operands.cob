*>--- conformance-case
*> id: suite14_fatal_ec_constant_operands
*> rules: [GR-14.6.13.1.3-p2, 2014-GR-14.6.12.1.2-p2,
*>    AR-15.84.3-2, 2014-AR-15.78.2-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> Fatal exception conditions whose cause is written in the source
      *> as constants. With checking enabled the statements are compiled,
      *> and each raises its condition at run time (§2014:14.6.12.1.2,
      *> §2023:14.6.13.1.3): the implementor may leave out the code only
      *> when checking is not enabled.
      *> E (6) is past OCCURS 5, S (7:2) is past PIC X(5), the divisor is
      *> 0 and the argument of SQRT is negative (§2014:15.78.2 AR2).
       >>TURN EC-BOUND-SUBSCRIPT EC-BOUND-REF-MOD CHECKING ON
       >>TURN EC-SIZE-ZERO-DIVIDE EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FECC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 TIMES.
       01 S PIC X(5) VALUE "HELLO".
       01 R PIC X(2) VALUE "??".
       01 N PIC 9(3) VALUE 7.
       01 V PIC 9(3)V9(4) VALUE 0.

       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT
               EC-BOUND-REF-MOD EC-SIZE-ZERO-DIVIDE
               EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       CHECKED-P.
           MOVE ALL "A" TO T.
           MOVE E (6) TO R.
           MOVE S (7:2) TO R.
           COMPUTE N = N / 0.
           COMPUTE V = FUNCTION SQRT (-1).
           DISPLAY "CHECKED-DONE".
           STOP RUN.
