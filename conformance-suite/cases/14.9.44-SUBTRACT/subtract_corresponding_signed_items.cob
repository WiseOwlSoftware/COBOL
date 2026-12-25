*>--- conformance-case
*> id: subtract_corresponding_signed_items
*> rules: [2002-GR-14.8.40.3-3, 2014-GR-14.9.40.3-3, GR-14.9.44.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.44.4 GR3 (§2014:14.9.40.3 GR3, §2002:14.8.40.3 GR3): "When format 3 is used, data items in
*> identifier-4 are subtracted from and stored in corresponding items in identifier-5."
*> The items are signed, so the direction of the subtraction shows: 10 less 3 is +7 and 2 less 9 is -7. C stands
*> in one group only and keeps its value, and the items of the first group are unchanged.
*> A compiler that subtracts in the other direction displays the opposite signs.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBCSGN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 A PIC S99 VALUE 3.
   05 B PIC S99 VALUE 9.
01 G2.
   05 B PIC S99 VALUE 2.
   05 C PIC S99 VALUE 5.
   05 A PIC S99 VALUE 10.
01 E1 PIC +99.
01 E2 PIC +99.
01 E3 PIC +99.
PROCEDURE DIVISION.
MAIN-P.
    SUBTRACT CORRESPONDING G1 FROM G2
    MOVE A OF G2 TO E1
    MOVE B OF G2 TO E2
    MOVE C OF G2 TO E3
    DISPLAY "SECOND GROUP " E1 " " E2 " " E3
    MOVE A OF G1 TO E1
    MOVE B OF G1 TO E2
    DISPLAY "FIRST GROUP  " E1 " " E2
    STOP RUN.
