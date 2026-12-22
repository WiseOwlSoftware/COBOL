*>--- conformance-case
*> id: pb7934_present_value_too_few_arguments
*> rules: [2002-AR-15.2-p5, 2014-AR-15.3-p8, AR-15.3-p8]
*> accept: {from: 2002}
*> source-format: free
*>---
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
*> kb/Work PB7934 - WiseOwl COBOL's determination D-ALL-SUBSCRIPT-ARGUMENTS
*> (docs/conformance/3) at every edition with the exception condition: a
*> table (ALL) with one current element gives PRESENT-VALUE a rate and no
*> amount. EC-ARGUMENT-FUNCTION is raised and P keeps its content.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7934G.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M PIC 9 VALUE 2.
01 U.
   05 A PIC 9 OCCURS 1 TO 3 TIMES DEPENDING ON M.
01 P PIC 9.99.
PROCEDURE DIVISION.
DECLARATIVES.
FN SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
FN-1.
    DISPLAY "EC-ARGUMENT-FUNCTION".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-1.
    MOVE 1 TO A(1).
    MOVE 2 TO A(2).
    COMPUTE P = FUNCTION PRESENT-VALUE(A(ALL)).
    DISPLAY "PRESENT-VALUE 2 " P.
    MOVE 1 TO M.
    MOVE 7 TO P.
    COMPUTE P = FUNCTION PRESENT-VALUE(A(ALL)).
    DISPLAY "PRESENT-VALUE 1 " P.
    STOP RUN.
