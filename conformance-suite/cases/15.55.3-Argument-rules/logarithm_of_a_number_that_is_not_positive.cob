*>--- conformance-case
*> id: logarithm_of_a_number_that_is_not_positive
*> rules: [AR-15.55.3-2, AR-15.56.3-2, 2014-AR-15.51.2-2, 2014-AR-15.52.2-2,
*>    2002-AR-15.43.2-2, 2002-AR-15.44.2-2, 2014-RV-15.6-T22.45, RV-15.6-T21.49]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> The argument of LOG and of LOG10 "shall be greater than zero"
*> (§2002:15.43.2 AR2, §2002:15.44.2 AR2 and the same rules of 2014 and
*> 2023). The logarithm of 1 is 0, that of 0.01 to base 10 is -2. Zero, -1
*> and -0.01 set EC-ARGUMENT-FUNCTION to exist.
*> Fails if zero alone is tested, or negative numbers alone, or if a
*> positive number below 1 is refused.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. LOGPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC S9V99.
01 E PIC -9.99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE 1 TO A
    COMPUTE E ROUNDED = FUNCTION LOG(A)
    DISPLAY "LOG 1       " E
    MOVE 0.01 TO A
    COMPUTE E ROUNDED = FUNCTION LOG10(A)
    DISPLAY "LOG10 0.01  " E
    MOVE 0 TO A
    DISPLAY "ZERO"
    COMPUTE E ROUNDED = FUNCTION LOG(A)
    COMPUTE E ROUNDED = FUNCTION LOG10(A)
    MOVE -1 TO A
    DISPLAY "-1"
    COMPUTE E ROUNDED = FUNCTION LOG(A)
    COMPUTE E ROUNDED = FUNCTION LOG10(A)
    MOVE -0.01 TO A
    DISPLAY "-0.01"
    COMPUTE E ROUNDED = FUNCTION LOG(A)
    COMPUTE E ROUNDED = FUNCTION LOG10(A)
    DISPLAY "END"
    STOP RUN.
