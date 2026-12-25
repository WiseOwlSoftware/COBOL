*>--- conformance-case
*> id: algebraic_functions_of_edited_items
*> rules: [2002-RV-15.5-T22.28, 2014-RV-15.6-T22.33, RV-15.6-T21.37,
*>    2002-RV-15.5-T22.41, 2014-RV-15.6-T22.48, RV-15.6-T21.52]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6 and §2002:15.5) lists
*> Anum1, Int1, Nat1 and Num1 for HIGHEST-ALGEBRAIC and LOWEST-ALGEBRAIC:
*> "Greatest algebraic value that may be represented in argument-1",
*> "Lowest algebraic value". An item of class alphanumeric or national is
*> here a numeric-edited one, of usage display or national (§2023:15.43.3
*> AR1, §2023:15.58.3 AR1).
*> ZZ9.99 shows 999.99 at most and no sign, so 0 is its lowest value.
*> -99.9 shows -99.9 to 99.9; national -99.99 shows -99.99 to 99.99.
*> A compiler that takes the digits before the point alone gives 999;
*> one that gives the length of the item's picture gives other nines.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABALG02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E1 PIC ZZ9.99.
01 E2 PIC -99.9.
01 E3 PIC -99.99 USAGE NATIONAL.
01 S2 PIC S9(3)V9.
01 E PIC -9999.999.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION HIGHEST-ALGEBRAIC(E1) TO E
    DISPLAY "HIGHEST ZZ9.99 " E
    MOVE FUNCTION LOWEST-ALGEBRAIC(E1) TO E
    DISPLAY "LOWEST ZZ9.99 " E
    MOVE FUNCTION HIGHEST-ALGEBRAIC(E2) TO E
    DISPLAY "HIGHEST -99.9 " E
    MOVE FUNCTION LOWEST-ALGEBRAIC(E2) TO E
    DISPLAY "LOWEST -99.9 " E
    MOVE FUNCTION HIGHEST-ALGEBRAIC(E3) TO E
    DISPLAY "HIGHEST NATIONAL -99.99 " E
    MOVE FUNCTION LOWEST-ALGEBRAIC(E3) TO E
    DISPLAY "LOWEST NATIONAL -99.99 " E
    MOVE FUNCTION HIGHEST-ALGEBRAIC(S2) TO E
    DISPLAY "HIGHEST S999V9 " E
    MOVE FUNCTION LOWEST-ALGEBRAIC(S2) TO E
    DISPLAY "LOWEST S999V9 " E
    STOP RUN.
