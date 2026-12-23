*>--- conformance-case
*> id: pb7930_least_binary_value
*> rules: [RV-15.63.4-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB7930 - the least value of a signed 16-byte binary container,
*> -2**127, beside a fraction: MIN returns its content (15.63.4 RV1) and
*> each receiver, of the same description, holds it. EXPR has the same value
*> through an expression of the two items. A processor that moves the exact
*> value to a carrier whose limit is 2**127 - 1 on both signs loses the
*> leading digit or raises a size error.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7930L.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 S PIC S9(19) COMP-5.
01 GX REDEFINES G PIC X(16).
01 F PIC S9V9(5) VALUE 1.5.
01 R PIC S9(19) COMP-5.
PROCEDURE DIVISION.
MAIN.
    MOVE X"80000000000000000000000000000000" TO GX
    MOVE FUNCTION MIN(F S) TO R
    DISPLAY "MOVE " R
    MOVE 0 TO R
    COMPUTE R = FUNCTION MIN(F S)
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "COMP " R
    END-COMPUTE
    MOVE 0 TO R
    COMPUTE R = S + F - F
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "EXPR " R
    END-COMPUTE
    STOP RUN.
