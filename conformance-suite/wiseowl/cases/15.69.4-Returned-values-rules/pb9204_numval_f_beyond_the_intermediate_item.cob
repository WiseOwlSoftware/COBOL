*>--- conformance-case
*> id: pb9204_numval_f_beyond_the_intermediate_item
*> rules: [RV-15.69.4-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-NUMVAL-F-CAPACITY (docs/conformance/3):
*> under standard-decimal arithmetic a NUMVAL-F argument in the form its rules
*> require, whose value the standard-decimal intermediate item cannot contain,
*> sets EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW, not EC-ARGUMENT-FUNCTION, at
*> 2014 and 2023 alike, whether the function stands alone or in an expression.
*> The receivers keep their content.
>>TURN EC-SIZE EC-ARGUMENT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9204D.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC X(8).
01 N PIC 9(4) VALUE 7.
PROCEDURE DIVISION.
DECLARATIVES.
SZ SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE EC-ARGUMENT.
SZ-1.
    DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-1.
    MOVE "7E+7000" TO S.
    COMPUTE N = FUNCTION NUMVAL-F(S).
    COMPUTE N = FUNCTION NUMVAL-F(S) + 1.
    MOVE "7E-7000" TO S.
    COMPUTE N = FUNCTION NUMVAL-F(S).
    COMPUTE N = FUNCTION NUMVAL-F(S) + 1.
    DISPLAY N.
    MOVE "7E+3" TO S.
    COMPUTE N = FUNCTION NUMVAL-F(S).
    DISPLAY N.
    STOP RUN.
