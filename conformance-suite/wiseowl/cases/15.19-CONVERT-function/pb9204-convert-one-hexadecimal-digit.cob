*>--- conformance-case
*> id: pb9204-convert-one-hexadecimal-digit
*> rules: [AR-15.19.3-4]
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-CONVERT-NOTE-3 (docs/conformance/3), example
*> b: X"41" is the one character A, one hexadecimal digit, and 15.19.3 AR4 asks
*> for "hexadecimal digits ... representing complete bytes".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9204A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC X(4).
PROCEDURE DIVISION.
MAIN-1.
    MOVE FUNCTION CONVERT(X"41" HEX ANUM) TO R
    DISPLAY R
    STOP RUN.
