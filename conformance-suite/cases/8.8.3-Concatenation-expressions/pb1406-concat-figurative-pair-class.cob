*>--- conformance-case
*> id: pb1406-concat-figurative-pair-class
*> rules: [SR-8.8.3.2-1, 2014-SR-8.8.3.2-1, 2002-SR-8.8.3.2-1, GR-8.8.3.3-1, 2014-GR-8.8.3.3-1, 2002-GR-8.8.3.3-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the class of each operand of an expression shows in the source text"}
*> control: pb1406-concat-figurative-pair-class-control
*> source-format: free
*>---
*> §2023:8.8.3.2 SR1: "Both operands shall be of the same class, either alphanumeric, boolean, or national, except that a
*> figurative constant may be specified as one or both operands."
*> SPACE & SPACE & N"AB" is (SPACE & SPACE) & N"AB" (§2023:8.8.3.1: the first operand may be a concatenation expression).
*> The pair of figurative constants is of class alphanumeric (§2023:8.8.3.3 GR1 b)) and it is no figurative constant, so
*> the second operator joins an alphanumeric and a national operand (kb/Work PB1406).
*> Fails if the class of the pair is left open and taken from the next operand or the receiver.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEG1406FPC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC N(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE SPACE & SPACE & N"AB" TO W-N *> <<
    IF W-N = N"  AB" DISPLAY "TWO SPACES AND AB" ELSE DISPLAY "OTHER" END-IF
    STOP RUN.
