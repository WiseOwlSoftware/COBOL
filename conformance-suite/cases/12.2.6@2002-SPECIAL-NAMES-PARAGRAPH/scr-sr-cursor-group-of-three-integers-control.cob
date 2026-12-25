*>--- conformance-case
*> id: scr-sr-cursor-group-of-three-integers-control
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-cursor-group-of-three-integers: the same program without the violation;
*> the group CUR-POS has two integers of 3 digits, in place of
*> three integers of 2 digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC053.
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
