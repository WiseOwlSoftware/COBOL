*>--- conformance-case
*> id: scr-sr-from-a-literal-move-does-not-allow-control
*> rules: [2002-SR-13.16.23.2-2, 2014-SR-13.18.25.2-2, SR-13.18.25.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-from-a-literal-move-does-not-allow: the same program without the violation;
*> the literal of the FROM clause is the alphanumeric literal "1.5"
*> in place of the numeric literal 1.5.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC066.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM "1.5".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
