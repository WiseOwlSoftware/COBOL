*>--- conformance-case
*> id: 2002-SR-12_2_6_2-25-3-control
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of 2002-SR-12_2_6_2-25-3: the same program without the violation; the item CUR-POS is an unsigned
*> integer of 6 digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC002.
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
