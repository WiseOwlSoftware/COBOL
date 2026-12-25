*>--- conformance-case
*> id: add_corresponding_composite_for_each_pair
*> rules: [2002-SR-14.8.2.2-1, 2014-SR-14.9.2.2-1, SR-14.9.2.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.2.3 SR1 c) (§2014:14.9.2.2 SR1, §2002:14.8.2.2 SR1): in format 3 the composite of operands is
*> determined "by using the two corresponding operands for each separate pair of corresponding data items."
*> P has 25 integer digits and Q 20 decimal digits. Each pair is within 31 digits; all four operands together
*> have 45. P is 2 + 5 = 7 and Q is .25 + .5 = .75.
*> A compiler that takes the operands of all pairs together does not translate the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 P PIC 9(25) VALUE 2.
   05 Q PIC V9(20) VALUE .25.
01 G2.
   05 P PIC 9(25) VALUE 5.
   05 Q PIC V9(20) VALUE .5.
01 E PIC 9.99.
PROCEDURE DIVISION.
P1.
    ADD CORRESPONDING G1 TO G2
    MOVE P OF G2 TO E
    DISPLAY E
    MOVE Q OF G2 TO E
    DISPLAY E
    STOP RUN.
