*>--- conformance-case
*> id: lengths_of_boolean_items_and_implicit_filler
*> rules: [RV-15.50.4-1, RV-15.50.4-5, RV-15.14.4-3, RV-15.14.4-4, 2002-RV-15.39.3-5,
*>    2014-RV-15.46.3-5, 2014-RV-15.13.3-3, 2002-RV-15.12.3-3,
*>    2002-RV-15.12.3-4, 2014-RV-15.13.3-4, 2002-RV-15.39.3-1,
*>    2014-RV-15.46.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.50.4 RV1: the length of a bit group (3 and 4 positions: 7),
*> of an elementary boolean item of usage bit (5), display (5) and
*> national (3), of a boolean literal (6) and of a boolean type
*> declaration (6) is "an integer equal to the length of argument-1 in
*> boolean positions".
*> §2023:15.14.4 RV4: an item that does not occupy an integral number
*> of bytes has the next larger integer: 1 byte for 3 bits and for a
*> bit group of 2 and 1.
*> §2023:15.50.4 RV5 and §2023:15.14.4 RV3: the length includes the
*> implicit filler. In an entry of T each item of one bit is followed
*> by an alphanumeric item, which begins at a character boundary
*> (§2023:8.5.1.6.3), so three pairs take the positions of three
*> characters and three more, whatever the size of a character. The
*> length L of the entry is therefore where its last character stands,
*> and 2 * L that of the second entry; and the bytes are three times
*> those of a character and one bit.
*> Fails if bits are counted as characters or bytes, if 3 bits give 0
*> bytes, or if the filler is left out: three characters and three bits
*> then take fewer positions.
IDENTIFICATION DIVISION.
PROGRAM-ID. BOOLLEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-BIT IS TYPEDEF PIC 1(6) USAGE BIT.
01 BG GROUP-USAGE BIT.
  05 BG1 PIC 1(3).
  05 BG2 PIC 1(4).
01 BB PIC 1(5) USAGE BIT.
01 BD PIC 1(5).
01 BN PIC 1(3) USAGE NATIONAL.
01 B3 PIC 1(3) USAGE BIT.
01 G3 GROUP-USAGE BIT.
  05 G31 PIC 1(2).
  05 G32 PIC 1.
01 ONE-X PIC X.
01 ONE-B PIC 1 USAGE BIT.
01 T.
  05 EN OCCURS 2 TIMES.
    10 A1 PIC 1 USAGE BIT.
    10 C1 PIC X.
    10 A2 PIC 1 USAGE BIT.
    10 C2 PIC X.
    10 A3 PIC 1 USAGE BIT.
    10 C3 PIC X.
01 L PIC 9(4).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(BG) TO E DISPLAY "BIT GROUP " E
    MOVE FUNCTION LENGTH(BB) TO E DISPLAY "BIT       " E
    MOVE FUNCTION LENGTH(BD) TO E DISPLAY "DISPLAY   " E
    MOVE FUNCTION LENGTH(BN) TO E DISPLAY "NATIONAL  " E
    MOVE FUNCTION LENGTH(B"101101") TO E DISPLAY "LITERAL   " E
    MOVE FUNCTION LENGTH(T-BIT) TO E DISPLAY "TYPE      " E
    MOVE FUNCTION BYTE-LENGTH(B3) TO E DISPLAY "BYTES     " E
    MOVE FUNCTION BYTE-LENGTH(G3) TO E DISPLAY "BYTES     " E
    MOVE "a" TO C1(1) MOVE "b" TO C2(1) MOVE "c" TO C3(1)
    MOVE "d" TO C1(2) MOVE "e" TO C2(2) MOVE "f" TO C3(2)
    MOVE FUNCTION LENGTH(EN(1)) TO L
    IF T(L:1) = "c" AND T(2 * L:1) = "f" DISPLAY "FILLER OK"
    ELSE DISPLAY "FILLER WRONG" END-IF
    IF FUNCTION LENGTH(T) = 2 * L DISPLAY "TABLE OK"
    ELSE DISPLAY "TABLE WRONG" END-IF
    IF FUNCTION BYTE-LENGTH(EN(1)) = 3 *
        (FUNCTION BYTE-LENGTH(ONE-X) + FUNCTION BYTE-LENGTH(ONE-B))
        DISPLAY "FILLER BYTES OK"
    ELSE DISPLAY "FILLER BYTES WRONG" END-IF
    STOP RUN.
