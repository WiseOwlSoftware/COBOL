*>--- conformance-case
*> id: pb8224-argument-list-not-closed-control
*> rules: [2002-SR-8.3.2-4, 2014-SR-8.3.2-4, SR-8.3.5-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb8224-argument-list-not-closed: the same program with
*> the right parenthesis. 12.5 reversed is 5.21.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8224H.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "12.5".
01 S PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION REVERSE(X) TO S.
    DISPLAY S.
    STOP RUN.
