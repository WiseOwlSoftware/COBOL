*>--- conformance-case
*> id: constant-record-item-of-an-inner-group-receiving-control
*> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of constant-record-item-of-an-inner-group-receiving: the item
*> of the inner group is the sending operand.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCRIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CR CONSTANT RECORD.
    05 CG.
        10 CN PIC 9(4) VALUE 7.
01 W PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    MOVE CN TO W
    IF W = 7 DISPLAY "SEVEN" ELSE DISPLAY "NOT SEVEN" END-IF
    STOP RUN.
