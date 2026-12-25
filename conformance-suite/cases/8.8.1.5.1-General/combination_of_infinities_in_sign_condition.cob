*>--- conformance-case
*> id: combination_of_infinities_in_sign_condition
*> rules: [GR-8.8.1.5.1-p3, 2014-GR-8.8.1.5-p3]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> §2014:8.8.1.5 p3 and §2023:8.8.1.5.1 p3: "the EC-DATA-INCOMPATIBLE exception condition is set to exist when an
*> operand, or a combination of operands, results in the signaling of an 'invalid operation' state" of ISO/IEC 60559.
*> There, infinity - infinity, infinity * 0 and infinity / infinity signal it, though neither operand alone does.
*> Infinity is a value of the decimal128 format of ISO/IEC 60559, and "Exception conditions encountered shall also be
*> the same as those that would be encountered had the operands been in decimal128 format" (§2014:8.8.1.5.1,
*> §2023:8.8.1.5.2). So the conversion of the operand raises no condition, and infinity + 1 is infinity, which is
*> positive.
*> The operand is in a sign condition, which §2014:14.6.12.2 GR3 and §2023:14.6.13.2 GR3 except from
*> EC-DATA-NOT-FINITE. Both conditions are checked, and the declarative names the one that exists. RESUME goes past
*> the IF statement.
>>TURN EC-DATA-INCOMPATIBLE EC-DATA-NOT-FINITE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. INFSIGN.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 Z PIC 9 VALUE 0.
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
    SET CONTENT OF F TO FLOAT-INFINITY
    DISPLAY "INFINITY PLUS ONE"
    IF F + ONE IS POSITIVE
        DISPLAY "  POSITIVE"
    ELSE
        DISPLAY "  NOT POSITIVE"
    END-IF
    DISPLAY "INFINITY MINUS INFINITY"
    IF F - F IS ZERO
        DISPLAY "  ZERO"
    ELSE
        DISPLAY "  NOT ZERO"
    END-IF
    DISPLAY "INFINITY TIMES ZERO"
    IF F * Z IS ZERO
        DISPLAY "  ZERO"
    ELSE
        DISPLAY "  NOT ZERO"
    END-IF
    DISPLAY "INFINITY OVER INFINITY"
    IF F / F IS ZERO
        DISPLAY "  ZERO"
    ELSE
        DISPLAY "  NOT ZERO"
    END-IF
    STOP RUN.
