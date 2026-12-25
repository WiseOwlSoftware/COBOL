*>--- conformance-case
*> id: scr-sr-global-without-an-entry-name-control
*> rules: [2002-SR-13.15.2-2, 2014-SR-13.17.2-2, SR-13.17.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-global-without-an-entry-name: the same program without the violation; the entry has the
*> screen-name SCR.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC010.
DATA DIVISION.
SCREEN SECTION.
01  SCR GLOBAL.
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
