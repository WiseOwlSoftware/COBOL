*>--- conformance-case
*> id: ord_of_an_alphabetic_and_a_national_character
*> rules: [AR-15.70.3-1, 2014-AR-15.65.2-1, 2002-AR-15.57.2-1,
*>    2014-RV-15.65-p1, 2002-RV-15.57-p1, RV-15.70.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The argument of ORD is one character of category alphabetic,
*> alphanumeric or national (§2023:15.70.3 AR1); the value is its
*> position in the program collating sequence of its class. The two
*> alphabets begin with C B A and with B A C, so A is third as an
*> alphabetic and an alphanumeric character and second as a national one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ORDCLS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS CBA
    FOR NATIONAL IS NBAC.
SPECIAL-NAMES.
    ALPHABET CBA FOR ALPHANUMERIC IS "C" "B" "A"
    ALPHABET NBAC FOR NATIONAL IS N"B" N"A" N"C".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A1 PIC A VALUE "A".
01 X1 PIC X VALUE "A".
01 N1 PIC N VALUE N"A".
01 R PIC 9.
01 X REDEFINES R PIC X.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = FUNCTION ORD(A1)
    DISPLAY "ALPHABETIC   " X
    COMPUTE R = FUNCTION ORD(X1)
    DISPLAY "ALPHANUMERIC " X
    COMPUTE R = FUNCTION ORD(N1)
    DISPLAY "NATIONAL     " X
    STOP RUN.
