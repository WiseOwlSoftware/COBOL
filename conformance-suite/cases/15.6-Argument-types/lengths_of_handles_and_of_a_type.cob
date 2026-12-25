*>--- conformance-case
*> id: lengths_of_handles_and_of_a_type
*> rules: [RV-15.6-T21.8, RV-15.6-T21.44, 2014-RV-15.6-T22.7,
*>    2014-RV-15.6-T22.40, 2002-RV-15.5-T22.7, 2002-RV-15.5-T22.34]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The tables of the functions (§2023:15.6, §2014:15.6, §2002:15.5) list
*> Ind1, Obj1, Ptr1 and Type1 among the arguments of LENGTH and of
*> BYTE-LENGTH: an index data item, an object reference, a pointer and a
*> type-name. The size of the first three is the implementor's, and at least
*> one position and one byte. T-ITEM is a type of 3 characters, and its bytes
*> are three times those of one character.
*> Fails if one of the four is refused or has the length 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. LENHAND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-ITEM TYPEDEF PIC X(3).
01 IX USAGE INDEX.
01 OB USAGE OBJECT REFERENCE.
01 PT USAGE POINTER.
01 C PIC X.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION LENGTH(IX) > 0 DISPLAY "INDEX, POSITIONS" END-IF
    IF FUNCTION BYTE-LENGTH(IX) > 0 DISPLAY "INDEX, BYTES" END-IF
    IF FUNCTION LENGTH(OB) > 0 DISPLAY "OBJECT, POSITIONS" END-IF
    IF FUNCTION BYTE-LENGTH(OB) > 0 DISPLAY "OBJECT, BYTES" END-IF
    IF FUNCTION LENGTH(PT) > 0 DISPLAY "POINTER, POSITIONS" END-IF
    IF FUNCTION BYTE-LENGTH(PT) > 0 DISPLAY "POINTER, BYTES" END-IF
    MOVE FUNCTION LENGTH(T-ITEM) TO E
    DISPLAY "TYPE, POSITIONS " E
    IF FUNCTION BYTE-LENGTH(T-ITEM) = 3 * FUNCTION BYTE-LENGTH(C)
        DISPLAY "TYPE, BYTES"
    END-IF
    STOP RUN.
