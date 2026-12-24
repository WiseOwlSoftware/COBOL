*>--- conformance-case
*> id: pb9203_numval_of_19_digits_at_85
*> rules: [AR-15.67.3-1, 1989-AR-A.2.29.3-2]
*> accept: [85]
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-85-ARGUMENT-BREACH (docs/conformance/3): at
*> COBOL-85 an argument that breaks its function's argument rules ends the run
*> unit. 1989:A.2.29.3 AR1: "digit is a string of one to 18 digits", and AR2
*> gives the same limit; the 31 digits of the later editions are not this
*> edition's. 18 digits have their value; the 19 digits of a literal end the
*> run, so AFTER is not shown.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9203A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(18).
PROCEDURE DIVISION.
MAIN-1.
    COMPUTE N = FUNCTION NUMVAL("1234567890.12345678") * 100000000.
    DISPLAY N.
    COMPUTE N = FUNCTION NUMVAL("1234567890.123456789").
    DISPLAY "AFTER".
    STOP RUN.
