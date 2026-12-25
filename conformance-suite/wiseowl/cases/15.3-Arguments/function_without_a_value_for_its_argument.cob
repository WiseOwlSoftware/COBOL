*>--- conformance-case
*> id: function_without_a_value_for_its_argument
*> rules: [GR-15.3-p5, DOC-A.1-90, DOC-A.1-70]
*> accept: {from: 2002}
*> requires: [A.3-22, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9757. NOT PORTABLE: how a FLOAT-LONG item holds an infinity or a NaN, and that native arithmetic carries it to the function, is the
*> implementor's.
*>
*> §2023:15.3: "If the evaluation of an argument results in an incorrect value for that argument or for the returned value according to the rules
*> specified in the function definition and no exception condition was raised during item identification or expression evaluation, the
*> EC-ARGUMENT-FUNCTION exception condition is set to exist". So at 2023, X an infinity or a NaN:
*> - SIN and COS return an approximation "greater than or equal to -1 and less than or equal to +1" (§2023:15.82.4, §2023:15.20.4) and TAN one of the
*>   tangent (§2023:15.89.4): an infinity has none, and a NaN neither. ATAN of an infinity is half of pi, its limit; of a NaN there is none.
*> - INTEGER returns "the greatest integer less than or equal to the value of argument-1" (§2023:15.44.4): none for either. INTEGER-PART,
*>   FRACTION-PART and REM name it in their expressions (§2023:15.49.4, §2023:15.42.4, §2023:15.77.4).
*> - ABS and SIGN choose an expression by whether the value is positive, zero or negative (§2023:15.7.4, §2023:15.81.4): an infinity has a sign,
*>   and a NaN is in none of the cases.
*> - SQRT, LOG and LOG10 of the infinity are the infinity; a NaN breaks their argument rule (zero or positive, greater than zero) at every
*>   edition (§2023:15.84.3 AR2, §2023:15.55.3 AR2, §2023:15.56.3 AR2). EXP and EXP10 are powers (§2023:15.34.4, §2023:15.35.4), and a power of a
*>   NaN is a NaN.
*> R keeps 7 where the condition is raised, and with checking off it is 0 (A.1 item 90). COBOL-2002 and COBOL-2014 set the condition for "an
*> incorrect value for that argument" alone (§2002:15.2, §2014:15.3), so there the first three groups return an infinity or a NaN, SIGN of a NaN 0,
*> and nothing is raised.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NOVALUEFN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC X(8).
01 X REDEFINES B USAGE FLOAT-LONG.
01 INF-B PIC X(8) VALUE X"7FF0000000000000".
01 INF REDEFINES INF-B USAGE FLOAT-LONG.
01 R USAGE FLOAT-LONG.
01 WHAT PIC X(16).
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D-EC-P.
    DISPLAY WHAT FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    DISPLAY "INFINITY, CHECKED"
    MOVE INF-B TO B
    PERFORM CHECKED-P
    DISPLAY "NAN, CHECKED"
    MOVE X"7FF8000000000000" TO B
    PERFORM CHECKED-P
    DISPLAY "INFINITY, UNCHECKED"
    MOVE INF-B TO B
    PERFORM UNCHECKED-P
    DISPLAY "NAN, UNCHECKED"
    MOVE X"7FF8000000000000" TO B
    PERFORM UNCHECKED-P
    STOP RUN.
SHOW-R.
    EVALUATE TRUE
        WHEN R NOT = R DISPLAY WHAT "NAN"
        WHEN R = INF DISPLAY WHAT "INFINITY"
        WHEN R = 0 DISPLAY WHAT "0"
        WHEN R = 1 DISPLAY WHAT "1"
        WHEN R = 7 DISPLAY WHAT "UNCHANGED"
        WHEN R > 1.5707 AND R < 1.5708 DISPLAY WHAT "HALF OF PI"
        WHEN OTHER DISPLAY WHAT "OTHER"
    END-EVALUATE.
CHECKED-P.
    MOVE 7 TO R MOVE "SIN" TO WHAT
    COMPUTE R = FUNCTION SIN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "COS" TO WHAT
    COMPUTE R = FUNCTION COS (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "TAN" TO WHAT
    COMPUTE R = FUNCTION TAN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "ATAN" TO WHAT
    COMPUTE R = FUNCTION ATAN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "INTEGER" TO WHAT
    COMPUTE R = FUNCTION INTEGER (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "INTEGER-PART" TO WHAT
    COMPUTE R = FUNCTION INTEGER-PART (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "FRACTION-PART" TO WHAT
    COMPUTE R = FUNCTION FRACTION-PART (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "REM" TO WHAT
    COMPUTE R = FUNCTION REM (X 3)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "ABS" TO WHAT
    COMPUTE R = FUNCTION ABS (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "SIGN" TO WHAT
    COMPUTE R = FUNCTION SIGN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "SQRT" TO WHAT
    COMPUTE R = FUNCTION SQRT (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "LOG" TO WHAT
    COMPUTE R = FUNCTION LOG (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "LOG10" TO WHAT
    COMPUTE R = FUNCTION LOG10 (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "EXP" TO WHAT
    COMPUTE R = FUNCTION EXP (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "EXP10" TO WHAT
    COMPUTE R = FUNCTION EXP10 (X)
    PERFORM SHOW-R
    CONTINUE.
>>TURN EC-ARGUMENT-FUNCTION CHECKING OFF
UNCHECKED-P.
    MOVE 7 TO R MOVE "SIN" TO WHAT
    COMPUTE R = FUNCTION SIN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "COS" TO WHAT
    COMPUTE R = FUNCTION COS (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "TAN" TO WHAT
    COMPUTE R = FUNCTION TAN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "ATAN" TO WHAT
    COMPUTE R = FUNCTION ATAN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "INTEGER" TO WHAT
    COMPUTE R = FUNCTION INTEGER (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "INTEGER-PART" TO WHAT
    COMPUTE R = FUNCTION INTEGER-PART (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "FRACTION-PART" TO WHAT
    COMPUTE R = FUNCTION FRACTION-PART (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "REM" TO WHAT
    COMPUTE R = FUNCTION REM (X 3)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "ABS" TO WHAT
    COMPUTE R = FUNCTION ABS (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "SIGN" TO WHAT
    COMPUTE R = FUNCTION SIGN (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "SQRT" TO WHAT
    COMPUTE R = FUNCTION SQRT (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "LOG" TO WHAT
    COMPUTE R = FUNCTION LOG (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "LOG10" TO WHAT
    COMPUTE R = FUNCTION LOG10 (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "EXP" TO WHAT
    COMPUTE R = FUNCTION EXP (X)
    PERFORM SHOW-R
    MOVE 7 TO R MOVE "EXP10" TO WHAT
    COMPUTE R = FUNCTION EXP10 (X)
    PERFORM SHOW-R
    CONTINUE.
