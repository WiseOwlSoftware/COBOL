*>--- conformance-case
*> id: scr-sr-cursor-group-with-an-alphanumeric-item-control
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-cursor-group-with-an-alphanumeric-item: the same program without the violation; the second
*> item of the group is an unsigned integer of 3 digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC006.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS.
    05  CUR-A PIC 9(3).
    05  CUR-B PIC 9(3).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
