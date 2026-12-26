*>--- conformance-case
*> id: table_length_functions_by_class
*> rules: [2002-RV-15.5-T22.34, 2014-RV-15.6-T22.40, RV-15.6-T21.44,
*>    2002-RV-15.5-T22.7, 2014-RV-15.6-T22.7, RV-15.6-T21.8, RV-15.14.4-1,
*>    2014-RV-15.13.3-1, 2002-RV-15.12.3-1, AR-15.14.3-1,
*>    2014-AR-15.13.2-1, 2002-AR-15.12.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6 and §2002:15.5) lists
*> Ind1, Obj1 and Ptr1 beside the other classes for LENGTH and BYTE-LENGTH:
*> "Length of argument-1 in number of character positions or number of
*> boolean positions" and "Length of argument-1 in number of bytes".
*> LENGTH counts national characters of a national item and boolean
*> positions of a boolean one, 4 and 12 here, and alphanumeric positions
*> otherwise. The bytes of a national character are the implementor's, so
*> BYTE-LENGTH of four of them is compared with four times that of one, and
*> one such character takes at least the byte of an alphanumeric one. GN is
*> an alphanumeric group of the size of N4, so its LENGTH is that size in
*> alphanumeric character positions, and BYTE-LENGTH of N4 is as many times
*> the bytes of "A". The size of an index, an object reference and a pointer is the
*> implementor's; it is at least 1.
*> A compiler that takes one of the classes for no argument refuses the
*> program; one that gives characters for bytes, or bytes for characters,
*> gives other values.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABLEN02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A5 PIC A(5).
01 X7 PIC X(7).
01 N1 PIC N.
01 N4 PIC N(4).
01 GN.
    05 GN4 PIC N(4).
01 B12 PIC 1(12) USAGE DISPLAY.
01 D6 PIC 9(4)V99.
01 IX USAGE INDEX.
01 OB USAGE OBJECT REFERENCE.
01 PT USAGE POINTER.
01 E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(A5) TO E
    DISPLAY "LENGTH ALPHABETIC " E
    MOVE FUNCTION LENGTH(X7) TO E
    DISPLAY "LENGTH ALPHANUMERIC " E
    MOVE FUNCTION LENGTH(N4) TO E
    DISPLAY "LENGTH NATIONAL " E
    MOVE FUNCTION LENGTH(B12) TO E
    DISPLAY "LENGTH BOOLEAN " E
    MOVE FUNCTION LENGTH(D6) TO E
    DISPLAY "LENGTH NUMERIC " E
    IF FUNCTION LENGTH(IX) > 0 DISPLAY "LENGTH INDEX TAKEN" END-IF
    IF FUNCTION LENGTH(OB) > 0 DISPLAY "LENGTH OBJECT TAKEN" END-IF
    IF FUNCTION LENGTH(PT) > 0 DISPLAY "LENGTH POINTER TAKEN" END-IF
    MOVE FUNCTION BYTE-LENGTH(A5) TO E
    DISPLAY "BYTE-LENGTH ALPHABETIC " E
    MOVE FUNCTION BYTE-LENGTH(X7) TO E
    DISPLAY "BYTE-LENGTH ALPHANUMERIC " E
    MOVE FUNCTION BYTE-LENGTH(B12) TO E
    DISPLAY "BYTE-LENGTH BOOLEAN " E
    MOVE FUNCTION BYTE-LENGTH(D6) TO E
    DISPLAY "BYTE-LENGTH NUMERIC " E
    IF FUNCTION BYTE-LENGTH(N1) > 0
        AND FUNCTION BYTE-LENGTH(N4) = 4 * FUNCTION BYTE-LENGTH(N1)
        DISPLAY "BYTE-LENGTH NATIONAL TAKEN"
    END-IF
    IF FUNCTION BYTE-LENGTH(N4)
        = FUNCTION LENGTH(GN) * FUNCTION BYTE-LENGTH("A")
        DISPLAY "BYTE-LENGTH NATIONAL IN BYTES"
    END-IF
    IF FUNCTION BYTE-LENGTH(IX) > 0 DISPLAY "BYTE-LENGTH INDEX TAKEN" END-IF
    IF FUNCTION BYTE-LENGTH(OB) > 0 DISPLAY "BYTE-LENGTH OBJECT TAKEN" END-IF
    IF FUNCTION BYTE-LENGTH(PT) > 0 DISPLAY "BYTE-LENGTH POINTER TAKEN" END-IF
    STOP RUN.
