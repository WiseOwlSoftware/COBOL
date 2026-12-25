*>--- conformance-case
*> id: scr-sr-crt-status-in-the-linkage-section-control
*> rules: [2002-SR-12.2.6.2-26, 2014-SR-12.3.6.2-30, SR-12.3.7.3-30]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-crt-status-in-the-linkage-section: the same program without the violation;
*> the item CRT-ST is described in the working-storage section in
*> place of the linkage section.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC055.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CRT-ST PIC X(4).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
