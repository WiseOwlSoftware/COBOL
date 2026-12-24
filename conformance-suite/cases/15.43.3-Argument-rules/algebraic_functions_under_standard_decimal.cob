*>--- conformance-case
*> id: algebraic_functions_under_standard_decimal
*> rules: [AR-15.43.3-2, RV-15.83.4-1]
*> accept: {from: 2023}
*> requires: [A.3-3, A.3-22]
*> source-format: free
*>---
*> §2023:15.43.3 AR2 excludes only a standard binary floating-point
*> usage under standard-decimal arithmetic, so HIGHEST-ALGEBRAIC takes
*> a fixed-point item (999.99), a numeric-edited one (99) and the
*> usages float-short and float-long, whose range is the implementor's
*> (§2023:13.18.60.4 GR13): only the order of their highest values is
*> shown.
*> §2023:15.83.4 RV1: any value the item may hold is one for which "an
*> IN-ARITHMETIC-RANGE test of argument 1 would return a true value".
*> It is true for the highest and the lowest value of each item, for
*> the smallest increment, which is above zero in the item, and for
*> zero; so the items are legal arguments of SMALLEST-ALGEBRAIC.
*> Fails if an item is refused, or if one of its values is out of the
*> range of the arithmetic.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALGDEC.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC S9(3)V99.
01 Q PIC Z9.
01 S USAGE FLOAT-SHORT.
01 D USAGE FLOAT-LONG.
01 E PIC -9(3).99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION HIGHEST-ALGEBRAIC(P) TO E DISPLAY "FIXED  " E
    MOVE FUNCTION HIGHEST-ALGEBRAIC(Q) TO E DISPLAY "EDITED " E
    IF FUNCTION HIGHEST-ALGEBRAIC(S) > 999
            AND FUNCTION HIGHEST-ALGEBRAIC(D)
                >= FUNCTION HIGHEST-ALGEBRAIC(S)
        DISPLAY "FLOATING OK"
    ELSE DISPLAY "FLOATING WRONG" END-IF
    MOVE FUNCTION HIGHEST-ALGEBRAIC(S) TO S
    MOVE FUNCTION HIGHEST-ALGEBRAIC(D) TO D
    DISPLAY "HIGHEST" PERFORM RANGE-P
    MOVE FUNCTION LOWEST-ALGEBRAIC(S) TO S
    MOVE FUNCTION LOWEST-ALGEBRAIC(D) TO D
    DISPLAY "LOWEST" PERFORM RANGE-P
    MOVE FUNCTION SMALLEST-ALGEBRAIC(S) TO S
    MOVE FUNCTION SMALLEST-ALGEBRAIC(D) TO D
    IF S > 0 AND D > 0 DISPLAY "SMALLEST" ELSE DISPLAY "ZERO" END-IF
    PERFORM RANGE-P
    MOVE 0 TO S D
    DISPLAY "ZERO" PERFORM RANGE-P
    STOP RUN.
RANGE-P.
    IF S IS IN-ARITHMETIC-RANGE AND D IS IN-ARITHMETIC-RANGE
        DISPLAY "IN RANGE"
    ELSE DISPLAY "OUT OF RANGE" END-IF.
