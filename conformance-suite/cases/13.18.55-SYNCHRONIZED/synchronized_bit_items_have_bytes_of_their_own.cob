*>--- conformance-case
*> id: synchronized_bit_items_have_bytes_of_their_own
*> rules: [2002-GR-13.16.53.3-1, 2002-GR-13.16.53.3-7,
*>    2002-GR-13.16.53.3-8, 2014-GR-13.18.55.3-1, 2014-GR-13.18.55.3-7,
*>    2014-GR-13.18.55.3-8, GR-13.18.55.4-2, GR-13.18.55.4-8, GR-13.18.55.4-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> G and Y: the unused bit positions count in the size of a bit group (its length is in
*> bits: G2 starts at bit 9) and of a strongly-typed group too.
*> §2023:13.18.55.4 GR2: the item is aligned "such that no other data item
*> occupies any of the byte positions between the leftmost and rightmost
*> natural boundaries delimiting this data item". The unused positions are
*> included in the size of the group that contains the item and in "the
*> number of bytes allocated when any such group item is the object of a
*> REDEFINES clause". GR8: the clause "applies to each occurrence of the
*> data item", and implicit filler "is generated for each occurrence". GR9
*> b): the filler before the item is in the size of the group and in the
*> bytes allocated. The rules are GR1, GR7 and GR8 of §2014:13.18.55.3 and
*> §2002:13.16.53.3.
*> The natural boundaries are the implementor's, but they stand between
*> bytes, so each synchronized bit item has at least a byte that no other
*> item uses. V: three bits, the second synchronized, in three bytes or
*> more, where P has one byte. W redefines V in three bytes: a store in W
*> leaves X as it is, and a compiler that allocates one byte for V refuses
*> W or changes X. T: three occurrences, three bytes or more. U: three
*> occurrences of a bit and a synchronized bit, six or more.
IDENTIFICATION DIVISION.
PROGRAM-ID. SYNCBITS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  P.
    05  P1 PIC 1 USAGE BIT.
    05  P2 PIC 1 USAGE BIT.
    05  P3 PIC 1 USAGE BIT.
01  S.
    05  V.
        10  V1 PIC 1 USAGE BIT.
        10  V2 PIC 1 USAGE BIT SYNCHRONIZED.
        10  V3 PIC 1 USAGE BIT.
    05  W REDEFINES V PIC X(3).
    05  X PIC X.
01  T.
    05  T1 PIC 1 USAGE BIT SYNCHRONIZED OCCURS 3 TIMES.
01  U.
    05  UT OCCURS 3 TIMES.
        10  U1 PIC 1 USAGE BIT.
        10  U2 PIC 1 USAGE BIT SYNCHRONIZED.
01  G GROUP-USAGE BIT.
    05  G1 PIC 1 USAGE BIT SYNCHRONIZED.
    05  G2 PIC 1 USAGE BIT SYNCHRONIZED.
01  ST TYPEDEF STRONG.
    05  ST1 PIC 1 USAGE BIT.
    05  ST2 PIC 1 USAGE BIT SYNCHRONIZED.
01  Y TYPE ST.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION BYTE-LENGTH (P) = 1 DISPLAY "P: ONE BYTE" ELSE DISPLAY "P: MORE" END-IF
    IF FUNCTION BYTE-LENGTH (V) < 3 DISPLAY "V: SHARED BYTES" ELSE DISPLAY "V: OWN BYTES" END-IF
    IF FUNCTION BYTE-LENGTH (T) < 3 DISPLAY "T: SHARED BYTES" ELSE DISPLAY "T: OWN BYTES" END-IF
    IF FUNCTION BYTE-LENGTH (U) < 6 DISPLAY "U: SHARED BYTES" ELSE DISPLAY "U: OWN BYTES" END-IF
    IF FUNCTION LENGTH (G) < 9 DISPLAY "G: SHARED BYTES" ELSE DISPLAY "G: OWN BYTES" END-IF
    IF FUNCTION BYTE-LENGTH (Y) < 2 DISPLAY "Y: SHARED BYTES" ELSE DISPLAY "Y: OWN BYTES" END-IF
    MOVE "#" TO X
    MOVE "abc" TO W
    DISPLAY "[" X "]"
    STOP RUN.
