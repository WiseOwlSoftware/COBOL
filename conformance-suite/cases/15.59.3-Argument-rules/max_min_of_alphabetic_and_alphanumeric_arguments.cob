*>--- conformance-case
*> id: max_min_of_alphabetic_and_alphanumeric_arguments
*> rules: [AR-15.59.3-2, AR-15.63.3-2, AR-15.71.3-3, AR-15.72.3-3,
*>    2014-AR-15.55.2-2, 2014-AR-15.59.2-2, 2014-AR-15.66.2-3,
*>    2014-AR-15.67.2-3, 2002-AR-15.47.2-2, 2002-AR-15.51.2-2,
*>    2002-AR-15.58.2-2, 2002-AR-15.59.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The arguments of MAX, MIN, ORD-MAX and ORD-MIN are of one class, but
*> alphabetic and alphanumeric ones may be mixed (§2023:15.59.3 AR2,
*> §2023:15.63.3 AR2, §2023:15.71.3 AR3, §2023:15.72.3 AR3). The alphabet
*> of the program orders the characters A, 1, B, 2, so the greatest value
*> is once the alphanumeric 2 and once the alphabetic B.
IDENTIFICATION DIVISION.
PROGRAM-ID. MIXCLS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS MIXED.
SPECIAL-NAMES.
    ALPHABET MIXED IS "A" "1" "B" "2".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A-A PIC A VALUE "A".
01 A-B PIC A VALUE "B".
01 X-1 PIC X VALUE "1".
01 X-2 PIC X VALUE "2".
01 C PIC X.
01 R PIC 9.
01 X REDEFINES R PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MAX(A-A X-2 A-B) TO C
    DISPLAY "MAX     " C
    MOVE FUNCTION MAX(X-1 A-B A-A) TO C
    DISPLAY "MAX     " C
    MOVE FUNCTION MIN(X-2 X-1 A-B) TO C
    DISPLAY "MIN     " C
    MOVE FUNCTION MIN(X-1 A-A "2") TO C
    DISPLAY "MIN     " C
    COMPUTE R = FUNCTION ORD-MAX(A-A X-2 A-B)
    DISPLAY "ORD-MAX " X
    COMPUTE R = FUNCTION ORD-MIN(X-2 A-B X-1 A-A)
    DISPLAY "ORD-MIN " X
    STOP RUN.
