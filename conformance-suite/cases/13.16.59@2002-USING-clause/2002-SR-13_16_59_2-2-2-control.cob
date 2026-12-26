*>--- conformance-case
*> id: 2002-SR-13_16_59_2-2-2-control
*> rules: [2002-SR-13.16.59.2-2, 2014-SR-13.18.61.2-2, SR-13.18.61.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of 2002-SR-13_16_59_2-2-2: the same program without the violation; the screen item has the PICTURE of
*> the item it uses.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRUSNGCK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC XX/X.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC XX/X USING WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
