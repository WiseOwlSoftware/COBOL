*>--- conformance-case
*> id: record_size_in_bytes_of_bit_items
*> rules: [GR-13.18.43.4-1, 2014-GR-13.18.43.3-1, 2002-GR-13.16.41.3-1,
*>    GR-13.18.43.4-3, 2014-GR-13.18.43.3-3, 2002-GR-13.16.41.3-3, 2002-GR-13.16.41.3-4, 2014-GR-13.18.43.3-4, GR-13.18.43.4-4,
*>    GR-13.18.60.4-7, 2014-GR-13.18.60.3-7, 2002-GR-13.16.58.3-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> K and M: "Each integer" of formats 1 and 3 is a number of bytes too. K-REC has 3
*> boolean positions in 1 byte and M-TWO 3 boolean positions and a character in 2
*> bytes, so RECORD CONTAINS 1 and 1 TO 2 hold them; counted in positions they would
*> not.
*> §2023:13.18.43.4 GR1: "Each integer in a RECORD clause specifies a
*> record size in terms of bytes." GR3: "the number of bytes required to
*> store the logical record, regardless of the types of characters used to
*> represent the items" "Implicit filler positions, if any, are included in
*> the size." The rules are GR1 and GR3 of §2014:13.18.43.3 and
*> §2002:13.16.41.3 too.
*> A compiler that counts positions gives the first record 3, not 1: it has
*> three boolean positions in one byte. The second has a bit, a character,
*> which begins at a byte (§2023:8.5.1.6.3), and a bit: 3 bytes with the
*> implicit filler, and 2 without it. The file is written again for each
*> and read by a second description that gives the size of the record.
IDENTIFICATION DIVISION.
PROGRAM-ID. RECBITS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "recbits.dat" ORGANIZATION SEQUENTIAL.
    SELECT H ASSIGN TO "recbits.dat" ORGANIZATION SEQUENTIAL.
    SELECT G ASSIGN TO "recbits.dat" ORGANIZATION SEQUENTIAL.
    SELECT K ASSIGN TO "recbitk.dat" ORGANIZATION SEQUENTIAL.
    SELECT M ASSIGN TO "recbitm.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  F RECORD IS VARYING IN SIZE FROM 1 TO 3 CHARACTERS.
01  R-BITS PIC 1(3) USAGE BIT.
FD  H RECORD IS VARYING IN SIZE FROM 1 TO 3 CHARACTERS.
01  R-FILL.
    05  B1 PIC 1 USAGE BIT.
    05  C1 PIC X.
    05  B2 PIC 1 USAGE BIT.
FD  G RECORD IS VARYING IN SIZE FROM 1 TO 3 CHARACTERS DEPENDING ON L.
01  G-REC PIC X(3).
FD  K RECORD CONTAINS 1 CHARACTERS.
01  K-REC PIC 1(3) USAGE BIT.
FD  M RECORD CONTAINS 1 TO 2 CHARACTERS.
01  M-ONE PIC 1(3) USAGE BIT.
01  M-TWO.
    05  M-B PIC 1(3) USAGE BIT.
    05  M-C PIC X.
WORKING-STORAGE SECTION.
01  L PIC 99 VALUE 0.
01  E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE B"101" TO R-BITS
    WRITE R-BITS
    CLOSE F
    PERFORM SHOW-P
    OPEN OUTPUT H
    MOVE B"1" TO B1 B2
    MOVE "C" TO C1
    WRITE R-FILL
    CLOSE H
    PERFORM SHOW-P
    OPEN OUTPUT K M
    MOVE B"101" TO K-REC
    WRITE K-REC
    MOVE B"110" TO M-B
    MOVE "C" TO M-C
    WRITE M-TWO
    CLOSE K M
    OPEN INPUT K M
    READ K AT END DISPLAY "NO RECORD" END-READ
    READ M AT END DISPLAY "NO RECORD" END-READ
    IF K-REC = B"101" DISPLAY "FORMAT 1" END-IF
    IF M-B = B"110" AND M-C = "C" DISPLAY "FORMAT 3" END-IF
    CLOSE K M
    STOP RUN.
SHOW-P.
    OPEN INPUT G
    READ G AT END DISPLAY "NO RECORD" END-READ
    MOVE L TO E
    DISPLAY "BYTES " E
    CLOSE G.
