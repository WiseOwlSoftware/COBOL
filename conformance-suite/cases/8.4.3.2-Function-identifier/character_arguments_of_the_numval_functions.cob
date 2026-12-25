*>--- conformance-case
*> id: character_arguments_of_the_numval_functions
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.67.3-1, 2014-AR-15.62.2-1, 2002-AR-15.54.2-1, AR-15.68.3-1,
*>    2014-AR-15.63.2-1, 2002-AR-15.55.2-1, AR-15.68.3-2,
*>    2002-AR-15.55.2-2, 2014-AR-15.63.2-2, AR-15.69.3-1,
*>    2014-AR-15.64.2-1, 2002-AR-15.56.2-1, AR-15.93.3-1,
*>    2014-AR-15.86.2-1, 2002-AR-15.75.2-1, 2002-AR-15.76.2-1,
*>    2014-AR-15.87.2-1, AR-15.94.3-1, 2002-AR-15.76.2-2, AR-15.95.3-1,
*>    2014-AR-15.88.2-1, 2002-AR-15.77.2-1, 2002-AR-15.55.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of numval-numeric-argument and the other tests that name
*> it: each function has an argument of the number, class, category and
*> type that its definition asks for (§2023:8.4.3.2.3 SR8). The flagged
*> tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. CHARACTE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "2.5".
01 N3 PIC 9V9 VALUE 2.5.
01 NC PIC N VALUE N"F".
01 XC PIC X VALUE "F".
01 XF PIC X(3) VALUE "F 7".
01 E PIC 9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL (X3) TO E
    DISPLAY "NUMVAL          " E
    MOVE FUNCTION NUMVAL-C (X3) TO E
    DISPLAY "NUMVAL-C        " E
    MOVE FUNCTION NUMVAL-C (XF XC) TO E
    DISPLAY "NUMVAL-C 2      " E
    MOVE FUNCTION NUMVAL-F (X3) TO E
    DISPLAY "NUMVAL-F        " E
    MOVE FUNCTION TEST-NUMVAL (X3) TO E
    DISPLAY "TEST-NUMVAL     " E
    MOVE FUNCTION TEST-NUMVAL-C (X3) TO E
    DISPLAY "TEST-NUMVAL-C   " E
    MOVE FUNCTION TEST-NUMVAL-C (XF XC) TO E
    DISPLAY "TEST-NUMVAL-C 2 " E
    MOVE FUNCTION TEST-NUMVAL-F (X3) TO E
    DISPLAY "TEST-NUMVAL-F   " E
    STOP RUN.
