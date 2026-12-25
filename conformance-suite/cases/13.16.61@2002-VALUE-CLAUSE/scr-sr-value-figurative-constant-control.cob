*>--- conformance-case
*> id: scr-sr-value-figurative-constant-control
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-value-figurative-constant: the same program with an alphanumeric literal in the VALUE clause
*> in place of the figurative constant SPACES.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC040.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
