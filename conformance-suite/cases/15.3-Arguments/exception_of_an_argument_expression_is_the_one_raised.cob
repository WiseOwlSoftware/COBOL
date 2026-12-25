*>--- conformance-case
*> id: exception_of_an_argument_expression_is_the_one_raised
*> rules: [GR-15.3-p5, 2014-GR-15.3-p5, 2002-GR-15.2-p3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:15.2 p3, §2014:15.3 p5 and §2023:15.3 p5: "If an exception condition
*> is raised during item identification or expression evaluation, that exception
*> condition is raised, not EC-ARGUMENT-FUNCTION."
*> The argument of SQRT is an expression that divides by zero, and an element
*> of a table outside its bounds. The last one is evaluated without an
*> exception and is negative, an incorrect value for SQRT.
*> Fails if the function raises EC-ARGUMENT-FUNCTION for an argument that has
*> no value, or raises nothing.
>>TURN EC-SIZE EC-BOUND-SUBSCRIPT EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGEXC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC 9 VALUE 0.
01 I PIC 9 VALUE 5.
01 N PIC S9 VALUE -4.
01 G.
   05 T PIC S9 OCCURS 3 TIMES VALUE 1.
01 R PIC 9V9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE EC-BOUND-SUBSCRIPT
        EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "DIVISION BY ZERO"
    COMPUTE R = FUNCTION SQRT(1 / Z - 1)
    DISPLAY "SUBSCRIPT"
    COMPUTE R = FUNCTION SQRT(T(I))
    DISPLAY "NEGATIVE VALUE"
    COMPUTE R = FUNCTION SQRT(N + 1)
    DISPLAY "END"
    STOP RUN.
