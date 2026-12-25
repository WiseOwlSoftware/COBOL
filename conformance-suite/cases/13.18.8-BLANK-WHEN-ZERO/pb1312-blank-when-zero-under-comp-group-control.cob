*>--- conformance-case
*> id: pb1312-blank-when-zero-under-comp-group-control
*> rules: [SR-13.18.8.3-2, 2014-SR-13.18.8.2-2, 2002-SR-13.16.8.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1312-blank-when-zero-under-comp-group: the group gives B usage DISPLAY, and the B that holds zero is
*> three spaces.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1312BK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H USAGE DISPLAY.
   05 B PIC 999 BLANK WHEN ZERO.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE ZERO TO B
    IF H = SPACES
        DISPLAY "BLANK"
    ELSE
        DISPLAY "NOT BLANK"
    END-IF
    STOP RUN.
