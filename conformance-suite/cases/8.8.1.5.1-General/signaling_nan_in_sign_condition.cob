*>--- conformance-case
*> id: signaling_nan_in_sign_condition
*> rules: [GR-8.8.1.5.1-p3, 2014-GR-8.8.1.5-p3]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> §2014:8.8.1.5 p3: "Unless specified otherwise in the rules, the EC-DATA-INCOMPATIBLE exception condition is set to exist
*> when an operand, or a combination of operands, results in the signaling of an 'invalid operation' state as described in
*> ISO/IEC/IEEE 60559:2011". There, an arithmetic operation on a signaling NaN signals invalid operation.
*> A NaN of a standard floating-point usage in an arithmetic statement is EC-DATA-NOT-FINITE instead (§2014:14.6.12.2 GR3),
*> which excepts "a sending item is referenced in a sign condition". So the arithmetic expression of a sign condition is where
*> the rule of standard-decimal arithmetic is seen: both conditions are checked, and the declarative names the one that
*> exists. Its arithmetic is "evaluated according to the rules of arithmetic in effect" (§2014:8.8.4.1.6.3 GR1).
*> RESUME goes past the IF statement, so neither branch is executed. A finite operand executes a branch.
*> A quiet NaN is an operand too, and no operation on it signals: the product is a quiet NaN (60559, 6.2), which is not zero, and
*> no condition exists. The multiplication alone is shown: an order comparison of a NaN may signal by itself.
>>TURN EC-DATA-INCOMPATIBLE EC-DATA-NOT-FINITE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SNANSIGN.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 ONE PIC 9 VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE EC-DATA-NOT-FINITE.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
    DISPLAY "SIGNALING NAN"
    PERFORM THREE-CONDITIONS
    SET CONTENT OF F TO FLOAT-NOT-A-NUMBER
    DISPLAY "QUIET NAN"
    PERFORM MULTIPLY-CONDITION
    MOVE 1.5 TO F
    DISPLAY "FINITE"
    PERFORM THREE-CONDITIONS
    STOP RUN.
THREE-CONDITIONS.
    DISPLAY " ADD"
    IF F + ONE IS POSITIVE
        DISPLAY "  POSITIVE"
    ELSE
        DISPLAY "  NOT POSITIVE"
    END-IF
    DISPLAY " SUBTRACT"
    IF ONE - F IS NEGATIVE
        DISPLAY "  NEGATIVE"
    ELSE
        DISPLAY "  NOT NEGATIVE"
    END-IF
    PERFORM MULTIPLY-CONDITION.
MULTIPLY-CONDITION.
    DISPLAY " MULTIPLY"
    IF F * ONE IS ZERO
        DISPLAY "  ZERO"
    ELSE
        DISPLAY "  NOT ZERO"
    END-IF.
