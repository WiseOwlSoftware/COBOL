*>--- conformance-case
*> id: scr-sr-cursor-usage-binary-control
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-cursor-usage-binary: the same program without the violation;
*> the item CUR-POS has no USAGE clause, so its usage is display.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC050.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
