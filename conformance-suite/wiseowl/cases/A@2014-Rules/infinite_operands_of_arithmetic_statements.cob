*>--- conformance-case
*> id: infinite_operands_of_arithmetic_statements
*> rules: [2014-DOC-A.1-63, DOC-A.1-70]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9790. NOT PORTABLE: an infinity in an item of a standard floating-point usage is the fatal EC-DATA-NOT-FINITE wherever it is sent
*> outside a class or a sign condition (§2023:14.6.13.2 GR3, §2014:14.6.12.2 GR3), and with checking for it off what follows is the implementor's
*> (§2023:14.6.13.1.3 GR8, §2014:14.6.12.1.2 GR5). docs/conformance section 3, D-FATAL-UNCHECKED, says that the infinity is the value sent,
*> and D-FLOAT-TO-SDIDI what the statements do with it, which the lines below show; the portable forms of the same operations are in
*> infinite_operands_in_sign_conditions. §2023:8.8.1.5.3 (§2014:8.8.1.5.2): addition, subtraction, multiplication and division are ISO/IEC 60559's, whose Clause 6 is
*> the arithmetic of infinities, and an infinity is a value of the decimal128 format, so its conversion raises no condition.
*> - infinity + 1, infinity - 1, infinity * 2 and infinity / 3 are infinity and 3 / infinity is zero: no condition, and the statement
*>   stores. An implementation that calls the operand too large names EC-SIZE-OVERFLOW here, or takes the SIZE ERROR phrase.
*> - infinity + -infinity, infinity - infinity, infinity * 0 and infinity / infinity signal the 'invalid operation' state: "the
*>   EC-DATA-INCOMPATIBLE exception condition is set to exist" (§2023:8.8.1.5.1 p3, §2014:8.8.1.5 p3). It is none of the causes of the size
*>   error condition (§2023:14.7.5, §2014:14.7.4), so neither phrase of the statement runs; the declarative does, and the receiver keeps 7.
*> - an infinite result has more integer digits than a fixed-point receiver: a size error (§2023:14.7.5, §2014:14.7.4).
*> - infinity / 0 is a division by zero, the size error condition (§2023:14.7.5, §2014:14.7.4), not an invalid operation.
*> EC-DATA-NOT-FINITE is not checked, so each operand reaches its operation.
>>TURN EC-DATA-INCOMPATIBLE EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. INFARITH.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 M USAGE FLOAT-BINARY-64.
01 R USAGE FLOAT-BINARY-64.
01 N PIC S9(4)V99.
01 Z PIC 9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    SET CONTENT OF F TO FLOAT-INFINITY
    DISPLAY "VALID"
    COMPUTE M = - F
    IF M < 0 AND M NOT = F DISPLAY "  NEGATIVE" END-IF
    MOVE 7 TO R
    ADD F 1 GIVING R
    PERFORM SHOW-R
    MOVE 7 TO R
    SUBTRACT 1 FROM F GIVING R
    PERFORM SHOW-R
    MOVE 7 TO R
    MULTIPLY F BY 2 GIVING R
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-MULTIPLY
    PERFORM SHOW-R
    MOVE 7 TO R
    DIVIDE F BY 3 GIVING R
    PERFORM SHOW-R
    MOVE 7 TO N
    DIVIDE 3 BY F GIVING N
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-DIVIDE
    PERFORM SHOW-N
    DISPLAY "INVALID"
    MOVE 7 TO R N
    ADD F M GIVING R
    PERFORM SHOW-R
    SUBTRACT F FROM F GIVING N
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-SUBTRACT
    PERFORM SHOW-N
    MULTIPLY F BY Z GIVING R
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-MULTIPLY
    PERFORM SHOW-R
    DIVIDE F BY F GIVING N ROUNDED
    PERFORM SHOW-N
    COMPUTE R = (F + 1) - (F * 2)
    PERFORM SHOW-R
    DISPLAY "RELATION"
    IF F - F = 0 DISPLAY "  EQUAL" ELSE DISPLAY "  UNEQUAL" END-IF
    DISPLAY "TOO LARGE FOR THE RECEIVER"
    COMPUTE N = F + 1
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    PERFORM SHOW-N
    DISPLAY "DIVISION BY ZERO"
    COMPUTE R = F / Z
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    PERFORM SHOW-R
    STOP RUN.
SHOW-R.
    EVALUATE TRUE
        WHEN R = F DISPLAY "  INFINITY"
        WHEN R = 7 DISPLAY "  UNCHANGED"
        WHEN OTHER DISPLAY "  OTHER"
    END-EVALUATE.
SHOW-N.
    EVALUATE N
        WHEN 0 DISPLAY "  ZERO"
        WHEN 7 DISPLAY "  UNCHANGED"
        WHEN OTHER DISPLAY "  OTHER"
    END-EVALUATE
    MOVE 7 TO N.
