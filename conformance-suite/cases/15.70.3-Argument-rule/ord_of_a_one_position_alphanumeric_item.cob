*>--- conformance-case
*> id: ord_of_a_one_position_alphanumeric_item
*> rules: [AR-15.70.3-1, 2014-AR-15.65.2-1, 2002-AR-15.57.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb658-ord-numeric-edited-argument: the item is of
*> category alphanumeric and one character position long, so ORD takes it
*> (§2023:15.70.3 AR1). "5" is the second character of the
*> alphabet.
IDENTIFICATION DIVISION.
PROGRAM-ID. ORDAN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS A15.
SPECIAL-NAMES.
    ALPHABET A15 IS "1" "5".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC X VALUE "5".
01 R PIC 9.
01 X REDEFINES R PIC X.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = FUNCTION ORD(ED)
    DISPLAY "ORD " X
    STOP RUN.
