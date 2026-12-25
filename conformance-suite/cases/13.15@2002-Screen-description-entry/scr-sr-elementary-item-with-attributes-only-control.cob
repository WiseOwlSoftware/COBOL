*>--- conformance-case
*> id: scr-sr-elementary-item-with-attributes-only-control
*> rules: [2002-SR-13.15.2-7, 2014-SR-13.17.2-7, SR-13.17.3-7]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-elementary-item-with-attributes-only: the same program without the violation;
*> the second item has a VALUE clause with an alphanumeric literal
*> beside its HIGHLIGHT clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC009.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 HIGHLIGHT VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
