*>--- conformance-case
*> id: add-corresponding-pair-over-31-digits
*> rules: [2002-SR-14.8.2.2-1, 2014-SR-14.9.2.2-1, SR-14.9.2.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: add_corresponding_composite_for_each_pair
*> source-format: free
*>---
*> §2023:14.9.2.3 SR1 c) (§2014:14.9.2.2, §2002:14.8.2.2): in
*> format 3 the composite of operands "is determined by using the
*> two corresponding operands for each separate pair of
*> corresponding data items." The pair Q has 20 digits before the
*> decimal point and 12 after it, 32 in all, which is more than
*> the 31 that the rules of the arithmetic statements allow. The
*> control has 20 digits in both. Fails if the marked line is
*> accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. S02ACP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 P PIC 9(25) VALUE 2.
   05 Q PIC 9(20) VALUE 1.
01 G2.
   05 P PIC 9(25) VALUE 5.
   05 Q PIC V9(12) VALUE .5.
01 E PIC 9.99.
PROCEDURE DIVISION.
P1.
    ADD CORRESPONDING G1 TO G2 *> <<
    MOVE P OF G2 TO E
    DISPLAY E
    MOVE Q OF G2 TO E
    DISPLAY E
    STOP RUN.
