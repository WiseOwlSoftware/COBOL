*>--- conformance-case
*> id: numval_signs_and_letters
*> rules: [AR-15.67.3-1, AR-15.67.3-5, RV-15.67.4-2, 2014-AR-15.62.2-1,
*>    2014-AR-15.62.2-5, 2014-RV-15.62.3-2, 2002-AR-15.54.2-1,
*>    2002-AR-15.54.2-3, 2002-RV-15.54.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The two formats of the argument of NUMVAL (§2023:15.67.3 AR1): the
*> sign before the number, spaces allowed on either side of it, or after
*> it; CR and DB in any mixture of capital and small letters, in an
*> alphanumeric and in a national argument. CR, DB and the minus sign
*> each make the value negative (§2023:15.67.4 RV2).
*> The period is the decimal separator (§2023:15.67.3 AR5): 12.5 is not
*> 125, and the comma of 12,5 is the third character and in error.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVSIGNS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -(4)9.99.
01 P PIC Z9.
01 X PIC X(8) VALUE "  - .75 ".
01 N PIC N(5) VALUE N" 6 Db".
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL("+ 12.5") TO E DISPLAY "1 " E
    MOVE FUNCTION NUMVAL(X) TO E DISPLAY "2 " E
    MOVE FUNCTION NUMVAL("-3.") TO E DISPLAY "3 " E
    MOVE FUNCTION NUMVAL("4 -") TO E DISPLAY "4 " E
    MOVE FUNCTION NUMVAL("5+") TO E DISPLAY "5 " E
    MOVE FUNCTION NUMVAL("12cr") TO E DISPLAY "6 " E
    MOVE FUNCTION NUMVAL("7 cR") TO E DISPLAY "7 " E
    MOVE FUNCTION NUMVAL("8dB") TO E DISPLAY "8 " E
    MOVE FUNCTION NUMVAL(N"9Cr") TO E DISPLAY "9 " E
    MOVE FUNCTION NUMVAL(N) TO E DISPLAY "N " E
    MOVE FUNCTION NUMVAL(N"3 CR") TO E DISPLAY "U " E
    MOVE FUNCTION TEST-NUMVAL("12,5") TO P DISPLAY "C " P
    STOP RUN.
