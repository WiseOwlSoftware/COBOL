*>--- conformance-case
*> id: standard_float_not_finite_sending
*> rules: [GR-14.6.13.2-3, 2014-GR-14.6.12.2-3, 2014-GR-14.6.12.1.5-T14.18, GR-14.6.13.1.6-T13.22]
*> accept: {from: 2014}
*> requires: [A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> §2014:14.6.12.2 GR3: when a sending operand of a standard floating-point usage is an infinity or a NaN, "the
*> EC-DATA-NOT-FINITE exception condition is set to exist, except in the following circumstances": the item is in a class
*> condition; it is in a sign condition; or the sending and receiving items of a MOVE have the same standard "floating-point
*> usage specification, with the exception of endianness". (The fourth exception, a VALIDATE statement, is an optional
*> element.)
*> Each content (an infinity, a quiet NaN, a signaling NaN, each negative) is used in the three exempt ways, which raise
*> nothing: the class condition; the sign condition, true for NEGATIVE by the sign of the content
*> (§2014:8.8.4.1.6.3 GR2b); the MOVE to an item of the same usage, which then has the same content. Then in three ways
*> that are not exempt: a COMPUTE, a MOVE to a display item and a MOVE to an item of another standard floating-point usage,
*> each EC-DATA-NOT-FINITE. The condition is fatal, so the declarative leaves by RESUME. A finite content raises nothing.
>>TURN EC-DATA-NOT-FINITE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NOTFINIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
01 G USAGE FLOAT-BINARY-64.
01 H USAGE FLOAT-BINARY-32.
01 N PIC S9(4).
01 E PIC -9.9.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    SET CONTENT OF F TO FLOAT-INFINITY SIGN NEGATIVE
    DISPLAY "INFINITY"
    PERFORM USE-F
    SET CONTENT OF F TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE
    DISPLAY "QUIET"
    PERFORM USE-F
    SET CONTENT OF F TO FLOAT-NOT-A-NUMBER-SIGNALING SIGN NEGATIVE
    DISPLAY "SIGNALING"
    PERFORM USE-F
    MOVE -1.5 TO F
    DISPLAY "FINITE"
    PERFORM USE-F
    MOVE G TO E
    DISPLAY "G " E
    STOP RUN.
USE-F.
    PERFORM SHOW-CLASS
    IF F IS NEGATIVE
        DISPLAY " NEGATIVE"
    ELSE
        DISPLAY " NOT NEGATIVE"
    END-IF
    MOVE 0 TO G
    MOVE F TO G
    IF G IS FLOAT-INFINITY OR G IS FLOAT-NOT-A-NUMBER
        DISPLAY " MOVED, NOT FINITE"
    ELSE
        DISPLAY " MOVED, FINITE"
    END-IF
    DISPLAY " COMPUTE"
    COMPUTE N = F + 1
    DISPLAY " MOVE TO DISPLAY"
    MOVE F TO N
    DISPLAY " MOVE TO FLOAT-BINARY-32"
    MOVE F TO H.
SHOW-CLASS.
    EVALUATE TRUE
        WHEN F IS FLOAT-INFINITY
            DISPLAY " CLASS INFINITY"
        WHEN F IS FLOAT-NOT-A-NUMBER-QUIET
            DISPLAY " CLASS QUIET"
        WHEN F IS FLOAT-NOT-A-NUMBER-SIGNALING
            DISPLAY " CLASS SIGNALING"
        WHEN F IS NUMERIC
            DISPLAY " CLASS NUMERIC"
        WHEN OTHER
            DISPLAY " NO CLASS"
    END-EVALUATE.
