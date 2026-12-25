*>--- conformance-case
*> id: scr-sr-sign-on-an-unsigned-screen-item-control
*> rules: [2002-SR-13.16.50.2-1, 2014-SR-13.18.52.2-1, SR-13.18.52.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-sign-on-an-unsigned-screen-item: the same program with the symbol S in the picture
*> character-string of the screen item (PIC S9(3)).
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC041.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 7.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER USING WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
