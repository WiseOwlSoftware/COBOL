*>--- conformance-case
*> id: size_error_zero_divide_2023
*> rules: [GR-14.7.5-L2.1, GR-14.7.5-p5, GR-14.7.5-L3.2]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.7.5, with the SIZE ERROR phrase: "If the size error condition occurred during the arithmetic operations specified
*> by the arithmetic statement, the values of all of the resultant data items remain unchanged from the values they had at
*> the start of the execution of the arithmetic statement." The divisor is zero in P1 to P3, each with two receivers or more.
*> Without the phrase ("If the size error condition exists and a SIZE ERROR phrase is not specified:"), "if the divisor in a
*> divide operation or the DIVIDE statement is zero, the EC-SIZE-ZERO-DIVIDE exception condition is set to exist": E1 is a
*> DIVIDE statement, E2 a divide operation of a COMPUTE statement, E3 one of a condition; each reaches the USE procedure.
*> E2 has a NOT ON SIZE ERROR phrase: "If a NOT SIZE ERROR phrase is specified, it is ignored."
*> Fails if a receiver of P1 to P3 changes or the phrase is not executed, or if one of E1 to E3 goes on without the
*> exception or with another one.
>>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SIZEZDIV23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC 9 VALUE 0.
01 N PIC 99 VALUE 40.
01 A PIC 99.
01 B PIC 99.
01 C PIC 99.
01 A-E PIC Z9.
01 B-E PIC Z9.
01 C-E PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
D-ZERO SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
D-ZERO-P.
    DISPLAY "USE " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    PERFORM SET-UP
    DIVIDE N BY Z GIVING A B
        ON SIZE ERROR DISPLAY "P1 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "P1 NO SIZE ERROR"
    END-DIVIDE
    PERFORM SHOW-ABC
    PERFORM SET-UP
    COMPUTE A B C = N + 5 / Z
        ON SIZE ERROR DISPLAY "P2 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "P2 NO SIZE ERROR"
    END-COMPUTE
    PERFORM SHOW-ABC
    PERFORM SET-UP
    DIVIDE N BY Z GIVING A REMAINDER C
        ON SIZE ERROR DISPLAY "P3 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "P3 NO SIZE ERROR"
    END-DIVIDE
    PERFORM SHOW-ABC.
    DISPLAY "E1".
    DIVIDE N BY Z GIVING A.
    DISPLAY "E2".
    COMPUTE B = N / Z
        NOT ON SIZE ERROR DISPLAY "E2 NO SIZE ERROR"
    END-COMPUTE.
    DISPLAY "E3".
    IF N / Z > 1
        DISPLAY "E3 TRUE"
    ELSE
        DISPLAY "E3 FALSE"
    END-IF.
    DISPLAY "DONE".
    STOP RUN.
SET-UP.
    MOVE 11 TO A
    MOVE 22 TO B
    MOVE 33 TO C.
SHOW-ABC.
    MOVE A TO A-E
    MOVE B TO B-E
    MOVE C TO C-E
    DISPLAY A-E " " B-E " " C-E.
