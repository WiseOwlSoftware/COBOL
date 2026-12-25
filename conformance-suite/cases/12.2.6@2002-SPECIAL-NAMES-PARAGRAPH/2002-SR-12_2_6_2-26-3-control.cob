*>--- conformance-case
*> id: 2002-SR-12_2_6_2-26-3-control
*> rules: [2002-SR-12.2.6.2-26, 2014-SR-12.3.6.2-30, SR-12.3.7.3-30]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of 2002-SR-12_2_6_2-26-3: the same program without the violation; the item CRT-ST is an alphanumeric
*> item of 4 characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC009.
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
