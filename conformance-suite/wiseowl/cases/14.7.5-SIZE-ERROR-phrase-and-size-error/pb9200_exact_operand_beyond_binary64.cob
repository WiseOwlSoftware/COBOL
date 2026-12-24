*>--- conformance-case
*> id: pb9200_exact_operand_beyond_binary64
*> rules: [GR-14.7.5-5, RV-15.69.4-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Native arithmetic with a FLOAT-LONG operand or receiver is WiseOwl COBOL's
*> binary64 intermediate, whose range is checked (docs/CONFORMANCE.md
*> DOC-A.1-179). An operand or argument whose exact value is outside that
*> range, a literal of 1.0E+400 or NUMVAL-F of "7E+999", is the size error
*> condition when it is brought into the intermediate item, too large and too
*> small alike, as a product outside the range is: the receiver keeps its
*> content. It is never infinity or zero.
*> Lines 1 to 9 are too large: a product with the function, with a literal, ADD
*> of the function, a sum past the range, SQRT of the function and of a
*> literal, SUM, MEAN and RANGE with a FLOAT-LONG argument. Lines 10 and 11 are
*> too small. Line 12 is in the range.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9200A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-LONG VALUE 1.
01 H USAGE FLOAT-LONG VALUE 1.
01 S PIC X(8) VALUE "7E+999".
01 U PIC X(8) VALUE "7E-999".
01 E PIC 9.
PROCEDURE DIVISION.
MAIN-1.
    COMPUTE F = FUNCTION NUMVAL-F(S) * H
        ON SIZE ERROR DISPLAY "1 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = 1.0E+400 * H
        ON SIZE ERROR DISPLAY "2 SIZE ERROR"
    END-COMPUTE
    ADD FUNCTION NUMVAL-F(S) TO F
        ON SIZE ERROR DISPLAY "3 SIZE ERROR"
    END-ADD
    COMPUTE F = 1.7E+308 + 1.7E+308 + H
        ON SIZE ERROR DISPLAY "4 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = FUNCTION SQRT(FUNCTION NUMVAL-F(S))
        ON SIZE ERROR DISPLAY "5 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = FUNCTION SQRT(1.0E+900)
        ON SIZE ERROR DISPLAY "6 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = FUNCTION SUM(H FUNCTION NUMVAL-F(S))
        ON SIZE ERROR DISPLAY "7 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = FUNCTION MEAN(H FUNCTION NUMVAL-F(S))
        ON SIZE ERROR DISPLAY "8 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = FUNCTION RANGE(H FUNCTION NUMVAL-F(S))
        ON SIZE ERROR DISPLAY "9 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = FUNCTION NUMVAL-F(U) * H
        ON SIZE ERROR DISPLAY "10 SIZE ERROR"
    END-COMPUTE
    COMPUTE F = FUNCTION SQRT(FUNCTION NUMVAL-F(U))
        ON SIZE ERROR DISPLAY "11 SIZE ERROR"
    END-COMPUTE
    MOVE F TO E
    DISPLAY "F KEEPS " E
    COMPUTE F = FUNCTION SQRT(FUNCTION NUMVAL-F("4E+0")) * H
        ON SIZE ERROR DISPLAY "12 SIZE ERROR"
    END-COMPUTE
    MOVE F TO E
    DISPLAY "12 STORES " E
    STOP RUN.
