*>--- conformance-case
*> id: scr-sr-cursor-group-of-2-and-4-digits-control
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-cursor-group-of-2-and-4-digits: the same program without the violation;
*> each of the two integers of the group CUR-POS has 3 digits, in
*> place of 2 and 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC052.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS.
    05  CUR-L PIC 9(3).
    05  CUR-C PIC 9(3).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
