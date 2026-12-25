*>--- conformance-case
*> id: usage_of_alphanumeric_and_national_functions
*> rules: [GR-15.2-1, 2014-GR-15.2-1, 2002-GR-15.1-1, GR-15.2-3,
*>    2014-GR-15.2-3, 2002-GR-15.1-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.2 item 1 (§2014:15.2, §2002:15.1): "Alphanumeric functions have
*> an implicit usage display." Item 3: national functions "are of the class
*> and category national" and "have an implicit usage national".
*> A result of four characters takes the bytes of an item of four
*> characters of the same usage, X4 or N4; BYTE-LENGTH is taken of both,
*> since the bytes of a national character are the implementor's. The
*> harness's compilers may give both usages one size, so the class is shown
*> too: DISPLAY-OF takes an argument of class national only (§2023:15.26.3
*> AR1) and NATIONAL-OF none of it (§2023:15.66.3 AR1). A compiler that
*> gives a result the usage of the other kind refuses the program, or the
*> bytes differ.
IDENTIFICATION DIVISION.
PROGRAM-ID. FUNUSE02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "abcd".
01 N4 PIC N(4) VALUE N"abcd".
01 R PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION BYTE-LENGTH(FUNCTION UPPER-CASE(X4))
        = FUNCTION BYTE-LENGTH(X4)
        DISPLAY "ALPHANUMERIC FUNCTION: BYTES OF USAGE DISPLAY"
    ELSE
        DISPLAY "ALPHANUMERIC FUNCTION: OTHER BYTES"
    END-IF
    IF FUNCTION BYTE-LENGTH(FUNCTION UPPER-CASE(N4))
        = FUNCTION BYTE-LENGTH(N4)
        AND FUNCTION BYTE-LENGTH(FUNCTION NATIONAL-OF(X4))
        = FUNCTION BYTE-LENGTH(N4)
        DISPLAY "NATIONAL FUNCTION: BYTES OF USAGE NATIONAL"
    ELSE
        DISPLAY "NATIONAL FUNCTION: OTHER BYTES"
    END-IF
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(FUNCTION UPPER-CASE(X4)))
        TO R
    DISPLAY R
    MOVE FUNCTION DISPLAY-OF(FUNCTION REVERSE(N4)) TO R
    DISPLAY R
    STOP RUN.
