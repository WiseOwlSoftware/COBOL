*>--- conformance-case
*> id: pb7742_standard_usage_nan_is_not_finite
*> rules: [GR-14.6.13.2-3, 2014-GR-14.6.12.2-3, 2014-GR-8.8.1.5-p3,
*>    2014-GR-14.6.12.1.5-T14.18]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7742, the standard floating-point usages. "When a sending operand is described with a standard floating-point usage, and the content of the
*> sending operand would evaluate to true in an infinity class condition or a not-a-number class condition, the EC-DATA-NOT-FINITE exception condition
*> is set to exist" (2014 14.6.12.2 GR3, 2023 14.6.13.2 GR3). So a FLOAT-BINARY-64 operand of a standard-decimal statement that is a quiet NaN, a signaling NaN or an
*> infinity meets that condition before the arithmetic's own rules are asked, and no SIZE ERROR phrase runs. All three conditions are
*> checked and the declarative names all three.
>>TURN EC-DATA-NOT-FINITE EC-DATA-INCOMPATIBLE EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7742C.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 R PIC S9(4)V99 VALUE 7.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE EC-DATA-INCOMPATIBLE EC-SIZE.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    SET CONTENT OF F TO FLOAT-NOT-A-NUMBER
    DISPLAY "QUIET"
    PERFORM ADD-ONE
    SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING
    DISPLAY "SIGNALING"
    PERFORM ADD-ONE
    SET CONTENT OF F TO FLOAT-INFINITY
    DISPLAY "INFINITY"
    PERFORM ADD-ONE
    DISPLAY "R " R
    MOVE 1.5 TO F
    DISPLAY "FINITE"
    PERFORM ADD-ONE
    DISPLAY "R " R
    STOP RUN.
ADD-ONE.
    COMPUTE R = F + 1
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE.
