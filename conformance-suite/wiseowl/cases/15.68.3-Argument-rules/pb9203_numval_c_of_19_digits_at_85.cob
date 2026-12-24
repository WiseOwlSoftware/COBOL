*>--- conformance-case
*> id: pb9203_numval_c_of_19_digits_at_85
*> rules: [AR-15.68.3-1, 1989-AR-A.2.30.3-3]
*> accept: [85]
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-85-ARGUMENT-BREACH (docs/conformance/3): at
*> COBOL-85 an argument that breaks its function's argument rules ends the run
*> unit. 1989:A.2.30.3 AR3 limits argument-1 of NUMVAL-C to 18 digits; the 31
*> digits of the later editions are not this edition's. 18 digits have their
*> value; the 19 digits of an item end the run, so AFTER is not shown.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9203B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(18).
01 S PIC X(30) VALUE "$123,456,789,012,345,678".
PROCEDURE DIVISION.
MAIN-1.
    COMPUTE N = FUNCTION NUMVAL-C(S).
    DISPLAY N.
    MOVE "$1,234,567,890,123,456,789" TO S.
    COMPUTE N = FUNCTION NUMVAL-C(S).
    DISPLAY "AFTER".
    STOP RUN.
