*>--- conformance-case
*> id: sqrt_of_zero_raises_no_exception
*> rules: [AR-15.84.3-2, 2014-AR-15.78.2-2, 2002-AR-15.68.2-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:15.68.2 AR2, §2014:15.78.2 AR2 and §2023:15.84.3 AR2: "The value of
*> argument-1 shall be zero or positive." With checking on, an incorrect value
*> raises EC-ARGUMENT-FUNCTION. The values are in N: zero, one hundredth, and
*> minus one hundredth, the greatest value of N that is incorrect.
*> R holds 9 before each statement; the square root of 0.01 is 0.1, which R
*> has as 0.10 to the hundredth, rounded.
*> Fails if zero raises the condition or is given no root, or if the negative
*> value does not raise it.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SQRTZERO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S9V99 VALUE 0.
01 R PIC 9.99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE 9 TO R
    COMPUTE R ROUNDED = FUNCTION SQRT(N)
    DISPLAY "ZERO " R
    MOVE 9 TO R
    MOVE 0.01 TO N
    COMPUTE R ROUNDED = FUNCTION SQRT(N)
    DISPLAY "POSITIVE " R
    MOVE -0.01 TO N
    DISPLAY "NEGATIVE"
    COMPUTE R ROUNDED = FUNCTION SQRT(N)
    DISPLAY "END"
    STOP RUN.
