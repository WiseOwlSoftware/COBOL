*>--- conformance-case
*> id: pb246_sqrt_absolute_value_and_domain
*> rules: [SR-10.6.2-5, AR-15.84.3-2, RV-15.84.4-4, 2014-RV-15.78.3-5]
*> accept: [2002, 2014]
*> requires: [A.3-46, A.4.12, arithmetic-standard-2002]
*> source-format: free
*>---
      *> kb/Work PB246 - FUNCTION SQRT: its returned value and its argument domain at 2002.
      *>
      *> §2002:15.68.3 RV2: "When standard arithmetic is in effect, the returned value is the absolute value of the
      *> exact square root of argument-1 truncated to 32 digits". PB246SQRTABS names ARITHMETIC IS STANDARD
      *> (§2002:11.8.4.2 GR2), so SQRT(4) is exactly 2; the native approximation (RV3) is not fixed by the standard.
      *>   SQ4 = 002.00   sqrt(4) = 2 stored in W-F PIC 9(3)V99, shown through the numeric-edited W-E PIC 9(3).99
      *>                  (a scaled item's display form is the implementor's, §2002:14.8.10.3 GR1)
      *>
      *> §2002:15.68.2 AR2: "The value of argument-1 shall be zero or positive." A negative value sets
      *> EC-ARGUMENT-FUNCTION (§2002:15.2 p3); with checking off "the implementor defines the result of the function
      *> reference", so no unchecked call is displayed. PB246SQRTON turns checking on: EC-ARGUMENT-FUNCTION is fatal,
      *> so the COMPUTE is interrupted and the declarative runs (§2002:14.5.12.1.2); it RESUMEs AT NEXT STATEMENT,
      *> past the COMPUTE, so W-F keeps its VALUE 0.
      *>   "  RAISED" then SQC = 000.00
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB246SQRTABS.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F  PIC 9(3)V99.
       01 W-E  PIC 9(3).99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W-F = FUNCTION SQRT(4)
           MOVE W-F TO W-E
           DISPLAY "SQ4=" W-E
           CALL "PB246SQRTON"
           STOP RUN.
       END PROGRAM PB246SQRTABS.

       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB246SQRTON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F  PIC 9(3)V99 VALUE 0.
       01 W-E  PIC 9(3).99.
       01 W-N  PIC S9(4) VALUE -4.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE W-F = FUNCTION SQRT(W-N)
           MOVE W-F TO W-E
           DISPLAY "SQC=" W-E
           GOBACK.
       END PROGRAM PB246SQRTON.
