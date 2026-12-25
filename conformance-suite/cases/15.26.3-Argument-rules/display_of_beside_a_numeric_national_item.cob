*>--- conformance-case
*> id: display_of_beside_a_numeric_national_item
*> rules: [AR-15.26.3-1, 2014-AR-15.23.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of display-of-a-numeric-national-item: DISPLAY-OF has an item
*> of class national (§2014:15.23.2 AR1, §2023:15.26.3 AR1), and the numeric
*> item of usage national is compared as a number.
IDENTIFICATION DIVISION.
PROGRAM-ID. DISPNUM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NU PIC 9(3) USAGE NATIONAL VALUE 123.
01 NA PIC N(3) VALUE N"456".
01 X PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    IF NU = 123 DISPLAY "NUMERIC" ELSE DISPLAY "WRONG" END-IF
    MOVE FUNCTION DISPLAY-OF(NA) TO X
    DISPLAY X
    STOP RUN.
