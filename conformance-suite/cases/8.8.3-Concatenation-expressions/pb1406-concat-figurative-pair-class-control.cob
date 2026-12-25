*>--- conformance-case
*> id: pb1406-concat-figurative-pair-class-control
*> rules: [SR-8.8.3.2-1, 2014-SR-8.8.3.2-1, 2002-SR-8.8.3.2-1, GR-8.8.3.3-1, 2014-GR-8.8.3.3-1, 2002-GR-8.8.3.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1406-concat-figurative-pair-class: the first operand is a national literal, so N" " & SPACE is
*> national and the second operator joins two national operands.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEG1406FPCC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC N(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE N" " & SPACE & N"AB" TO W-N *> <<
    IF W-N = N"  AB" DISPLAY "TWO SPACES AND AB" ELSE DISPLAY "OTHER" END-IF
    STOP RUN.
