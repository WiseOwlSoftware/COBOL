*>--- conformance-case
*> id: scr-sr-sign-on-an-alphanumeric-screen-item-control
*> rules: [2002-SR-13.16.50.2-1, 2014-SR-13.18.52.2-1, SR-13.18.52.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-sign-on-an-alphanumeric-screen-item: the same program with the screen item and the item of
*> its USING clause numeric with the symbol S in their picture character-strings (PIC S9(3)).
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC063.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC S9(3) VALUE 7.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC S9(3) SIGN IS TRAILING USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
