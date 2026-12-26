*>--- conformance-case
*> id: lengths_of_bits_and_of_a_type
*> rules: [RV-15.14.4-1, RV-15.14.4-4, 2014-RV-15.13.3-1, 2014-RV-15.13.3-4,
*>    2002-RV-15.12.3-1, 2002-RV-15.12.3-4, RV-15.6-T21.8, RV-15.6-T21.44,
*>    2014-RV-15.6-T22.7, 2014-RV-15.6-T22.40, 2002-RV-15.5-T22.7,
*>    2002-RV-15.5-T22.34, AR-15.14.3-1, AR-15.50.3-1, 2014-AR-15.13.2-1,
*>    2014-AR-15.46.2-1, 2002-AR-15.12.2-1, 2002-AR-15.39.2-1,
*>    GR-13.16.4-2, 2014-GR-13.16.3-2, 2002-GR-13.14.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> LENGTH and BYTE-LENGTH of items of usage bit and of a type-name.
*> The table of the functions: LENGTH is the "Length of argument-1 in number
*> of character positions or number of boolean positions", BYTE-LENGTH the
*> length "in number of bytes" (§2023:15.6, §2014:15.6, §2002:15.5), and both
*> take a type-name (§2023:15.14.3 AR1 and 15.50.3 AR1, §2014:15.13.2 AR1 and
*> 15.46.2 AR1, §2002:15.12.2 AR1 and 15.39.2 AR1).
*> Two bits are two boolean positions and take one byte, "rounded to the next
*> larger integer value" (§2023:15.14.4 RV4). Sixteen bits take more bytes than
*> two do in no case and fewer bytes than positions in every case. T-ITEM has
*> 3 characters, T-GROUP 3 + 2 * 5 = 13, and no item has either type; their
*> bytes are 3 and 13 times those of one character.
*> The four national characters of N4, and of a national literal, have the
*> number of bytes that the group GN has, whose one item is as long as N4: GN
*> is no national group, so LENGTH gives it "in alphanumeric character
*> positions" (§2023:15.50.4 RV3, §2014:15.46.3 RV3, §2002:15.39.3 RV3).
*> Fails if BYTE-LENGTH counts boolean positions, if a part of a byte is
*> dropped, if a type-name is refused or has the length 0, or if BYTE-LENGTH
*> counts national characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. LENBITS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-ITEM TYPEDEF PIC X(3).
01 T-GROUP TYPEDEF.
   05 TA PIC X(3).
   05 TB PIC X(5) OCCURS 2 TIMES.
01 B2 PIC 1(2) USAGE BIT.
01 B16 PIC 1(16) USAGE BIT.
01 C PIC X.
01 N4 PIC N(4).
01 GN.
   05 GN4 PIC N(4).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(B2) TO E
    DISPLAY "TWO BITS, POSITIONS     " E
    MOVE FUNCTION BYTE-LENGTH(B2) TO E
    DISPLAY "TWO BITS, BYTES         " E
    MOVE FUNCTION LENGTH(B16) TO E
    DISPLAY "SIXTEEN BITS, POSITIONS " E
    IF FUNCTION BYTE-LENGTH(B16) < 16
        DISPLAY "SIXTEEN BITS, FEWER BYTES"
    ELSE
        DISPLAY "SIXTEEN BITS, NOT FEWER BYTES"
    END-IF
    MOVE FUNCTION LENGTH(T-ITEM) TO E
    DISPLAY "TYPE OF AN ITEM         " E
    MOVE FUNCTION LENGTH(T-GROUP) TO E
    DISPLAY "TYPE OF A GROUP         " E
    IF FUNCTION BYTE-LENGTH(T-ITEM) = 3 * FUNCTION BYTE-LENGTH(C)
        DISPLAY "TYPE OF AN ITEM, BYTES  OK"
    ELSE
        DISPLAY "TYPE OF AN ITEM, BYTES  WRONG"
    END-IF
    IF FUNCTION BYTE-LENGTH(T-GROUP) = 13 * FUNCTION BYTE-LENGTH(C)
        DISPLAY "TYPE OF A GROUP, BYTES  OK"
    ELSE
        DISPLAY "TYPE OF A GROUP, BYTES  WRONG"
    END-IF
    IF FUNCTION BYTE-LENGTH(N4) = FUNCTION LENGTH(GN) * FUNCTION BYTE-LENGTH(C)
        DISPLAY "NATIONAL ITEM, BYTES    OK"
    ELSE
        DISPLAY "NATIONAL ITEM, BYTES    WRONG"
    END-IF
    IF FUNCTION BYTE-LENGTH(N"ABCD") = FUNCTION LENGTH(GN) * FUNCTION BYTE-LENGTH(C)
        DISPLAY "NATIONAL LITERAL, BYTES OK"
    ELSE
        DISPLAY "NATIONAL LITERAL, BYTES WRONG"
    END-IF
    STOP RUN.
