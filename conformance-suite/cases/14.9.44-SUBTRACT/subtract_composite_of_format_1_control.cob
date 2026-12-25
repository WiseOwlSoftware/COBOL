*>--- conformance-case
*> id: subtract_composite_of_format_1_control
*> rules: [SR-14.9.44.3-1, 2014-SR-14.9.40.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of subtract_composite_of_format_1: the composite of A and B has
*> 18 + 13 = 31 digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBCOMP1C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9(13) VALUE 1.
01 B PIC 9(18) VALUE 7.
PROCEDURE DIVISION.
MAIN-P.
    SUBTRACT A FROM B
    IF B = 6 DISPLAY "OK" END-IF
    STOP RUN.
