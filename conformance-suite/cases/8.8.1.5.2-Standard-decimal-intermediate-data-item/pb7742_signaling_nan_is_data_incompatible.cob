*>--- conformance-case
*> id: pb7742_signaling_nan_is_data_incompatible
*> rules: [GR-8.8.1.5.2-p3, GR-8.8.1.5.1-p3, 2014-GR-8.8.1.5-p3, 2014-GR-8.8.1.5.1-p3]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-22, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7742. Standard-decimal arithmetic, 2014 8.8.1.5 (2023 8.8.1.5.1): "the EC-DATA-INCOMPATIBLE exception condition is set to exist
*> when an operand, or a combination of operands, results in the signaling of an 'invalid operation' state as described in ISO/IEC/IEEE
*> 60559". Any operation over a signaling NaN signals it. The items are FLOAT-LONG and FLOAT-SHORT, whose NaN is no EC-DATA-NOT-FINITE (that
*> rule, 2014 14.6.12.2 GR3 and 2023 14.6.13.2 GR3, is for the standard floating-point usages). The condition is not one of
*> the size error condition's causes (2014 14.7.4, 2023 14.7.5), so neither SIZE ERROR phrase runs: it is fatal, the declarative runs and RESUME
*> goes to the next statement. The bytes are ISO/IEC 60559's, high-order first, the format this implementation gives those usages.
*> The last two are the control: a finite operand, whose sum is stored, and an infinite one: infinity + 1 is no invalid operation but the
*> infinity, a value with more integer digits than R has, and so a size error (2014 14.7.4, 2023 14.7.5).
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7742A.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 LONG-CHARS.
   05 LONG-HEX PIC X(8).
01 LONG-VIEW REDEFINES LONG-CHARS.
   05 J USAGE FLOAT-LONG.
01 SHORT-CHARS.
   05 SHORT-HEX PIC X(4).
01 SHORT-VIEW REDEFINES SHORT-CHARS.
   05 S USAGE FLOAT-SHORT.
01 R PIC S9(4)V99 VALUE 7.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    MOVE X"7FF0000000000001" TO LONG-HEX
    MOVE X"7F800001" TO SHORT-HEX
    DISPLAY "LONG"
    COMPUTE R = J + 1
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    DISPLAY "SHORT"
    MULTIPLY S BY 2 GIVING R
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-MULTIPLY
    DISPLAY "NO PHRASE"
    COMPUTE R = J / 3
    DISPLAY "RELATION"
    IF J * 2 = 1 DISPLAY "  EQUAL" ELSE DISPLAY "  UNEQUAL" END-IF
    DISPLAY "R " R
    MOVE X"3FF8000000000000" TO LONG-HEX
    DISPLAY "FINITE"
    COMPUTE R = J + 1
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    DISPLAY "R " R
    MOVE X"7FF0000000000000" TO LONG-HEX
    DISPLAY "INFINITE"
    COMPUTE R = J + 1
        ON SIZE ERROR DISPLAY "  SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    DISPLAY "R " R
    STOP RUN.
