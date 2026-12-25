*>--- conformance-case
*> id: infinite_arguments_under_standard_decimal
*> rules: [2014-DOC-A.1-63, DOC-A.1-70]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9790 and PB9757. NOT PORTABLE: an infinity in an item of a standard floating-point usage is the fatal EC-DATA-NOT-FINITE where a
*> function refers to it (§2023:14.6.13.2 GR3, §2014:14.6.12.2 GR3), and with checking for it off what follows is the implementor's
*> (§2023:14.6.13.1.3 GR8, §2014:14.6.12.1.2 GR5): the infinity is the value sent (docs/conformance section 3, D-FATAL-UNCHECKED). The function
*> then does with it what its own rules say. §2023:15.4.1 r1: under standard-decimal arithmetic "the returned value shall equal the value of
*> the equivalent arithmetic expression". With F the infinity and M its negative:
*> - SUM (F 1) is F + 1, MEAN (F 1) (F + 1) / 2, MIDRANGE (F 1) (F + 1) / 2 and RANGE (F 1) F - 1: infinity, and no condition;
*> - SUM (F M) is F + M, RANGE (F F) F - F, REM (5 F) 5 - F * 0, MEAN (F M) (F + M) / 2 and VARIANCE (F 1), whose mean is F, begins with
*>   F - F: each has an invalid operation, for which "the EC-DATA-INCOMPATIBLE exception condition is set to exist" (§2023:8.8.1.5.1 p3).
*> - INTEGER (F) is the greatest integer not above an infinity, and there is none; INTEGER-PART (F), FRACTION-PART (F) and REM (F 3), whose
*>   quotient F / 3 is the infinity, name that INTEGER in their expressions; SIN (F) lies in -1 to +1, and an infinity has no sine. From
*>   COBOL-2023 "an incorrect value ... for the returned value" is EC-ARGUMENT-FUNCTION (§2023:15.3). §2014:15.3 says it of the argument
*>   alone, so at 2014 INTEGER (F) and INTEGER-PART (F) are F, FRACTION-PART (F) and REM (F 3) subtract F from F, the invalid operation, and SIN
*>   (F) is a NaN with no condition (D-FLOAT-TO-SDIDI).
*> R keeps 7 where a condition exists.
>>TURN EC-DATA-INCOMPATIBLE EC-ARGUMENT-FUNCTION EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. INFFUNC.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 M USAGE FLOAT-BINARY-64.
01 R USAGE FLOAT-BINARY-64.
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
    COMPUTE M = - F
    MOVE 7 TO R
    DISPLAY "SUM (F 1)"
    COMPUTE R = FUNCTION SUM (F 1)
    PERFORM SHOW-R
    DISPLAY "MEAN (F 1)"
    COMPUTE R = FUNCTION MEAN (F 1)
    PERFORM SHOW-R
    DISPLAY "MIDRANGE (F 1)"
    COMPUTE R = FUNCTION MIDRANGE (F 1)
    PERFORM SHOW-R
    DISPLAY "RANGE (F 1)"
    COMPUTE R = FUNCTION RANGE (F 1)
    PERFORM SHOW-R
    DISPLAY "SUM (F M)"
    COMPUTE R = FUNCTION SUM (F M)
    PERFORM SHOW-R
    DISPLAY "MEAN (F M)"
    COMPUTE R = FUNCTION MEAN (F M)
    PERFORM SHOW-R
    DISPLAY "RANGE (F F)"
    COMPUTE R = FUNCTION RANGE (F F)
    PERFORM SHOW-R
    DISPLAY "INTEGER (F)"
    COMPUTE R = FUNCTION INTEGER (F)
    PERFORM SHOW-R
    DISPLAY "INTEGER-PART (F)"
    COMPUTE R = FUNCTION INTEGER-PART (F)
    PERFORM SHOW-R
    DISPLAY "SIN (F)"
    COMPUTE R = FUNCTION SIN (F)
    PERFORM SHOW-R
    DISPLAY "FRACTION-PART (F)"
    COMPUTE R = FUNCTION FRACTION-PART (F)
    PERFORM SHOW-R
    DISPLAY "REM (F 3)"
    COMPUTE R = FUNCTION REM (F 3)
    PERFORM SHOW-R
    DISPLAY "REM (5 F)"
    COMPUTE R = FUNCTION REM (5 F)
    PERFORM SHOW-R
    DISPLAY "VARIANCE (F 1)"
    COMPUTE R = FUNCTION VARIANCE (F 1)
    PERFORM SHOW-R
    DISPLAY "SUM (F M) IN A RELATION"
    IF FUNCTION SUM (F M) = 0 DISPLAY "  EQUAL" ELSE DISPLAY "  UNEQUAL" END-IF
    STOP RUN.
SHOW-R.
    EVALUATE TRUE
        WHEN R = F DISPLAY "  INFINITY"
        WHEN R = 7 DISPLAY "  UNCHANGED"
        WHEN R IS FLOAT-NOT-A-NUMBER DISPLAY "  NAN"
        WHEN OTHER DISPLAY "  OTHER"
    END-EVALUATE
    MOVE 7 TO R.
