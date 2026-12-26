*>--- conformance-case
*> id: subtract_corresponding_rounds_the_intermediate
*> rules: [GR-14.9.44.4-3, 2014-GR-14.9.40.3-3, 2014-GR-14.9.40.3-1,
*>    GR-14.9.44.4-1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
*> §2023:14.9.44.4 GR3 (§2014:14.9.40.3 GR3): under standard-decimal arithmetic
*> SUBTRACT CORRESPONDING gives, for each pair, the result of the arithmetic
*> expression (G2's item - G1's item).
*> The first pair is 10**30 - 0.00004, which has 35 significant digits: the
*> intermediate of 34 digits (§2023:8.8.1.5.2) is 10**30, so P keeps its value.
*> A compiler that subtracts exactly and truncates into P shows a blank and
*> thirty nines. The second pair is 5 - 2 = 3. The same subtraction of the two
*> items alone gives the same result.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBCORRI.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 P PIC V9(5) VALUE .00004.
   05 Q PIC 9 VALUE 2.
01 G2.
   05 P PIC 9(31) VALUE 1000000000000000000000000000000.
   05 Q PIC 9 VALUE 5.
01 PE PIC Z(30)9.
01 QE PIC Z.
PROCEDURE DIVISION.
MAIN-P.
    SUBTRACT CORRESPONDING G1 FROM G2
    MOVE P OF G2 TO PE
    MOVE Q OF G2 TO QE
    DISPLAY "P=" PE
    DISPLAY "Q=" QE
    SUBTRACT P OF G1 FROM P OF G2
    MOVE P OF G2 TO PE
    DISPLAY "P=" PE
    STOP RUN.
