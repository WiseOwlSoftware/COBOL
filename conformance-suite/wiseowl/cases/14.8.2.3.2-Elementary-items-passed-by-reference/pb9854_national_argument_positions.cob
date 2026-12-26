*>--- conformance-case
*> id: pb9854_national_argument_positions
*> rules: [GR-14.8.2.3.2-L2.1, GR-14.2.3-8]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> The implementor's definition D-NATIONAL-ARGUMENT: the length of an
*> elementary item is counted in its own character positions, so PIC N(4)
*> and PIC X(4) are of the same length and share their positions, and a
*> group is laid over bytes, two to a national character.
*> DERIVATION. SA reads the four characters wxyz and stores AB over the
*> first two: NA is AByz. SG lies over the eight bytes of NA, in which
*> each letter follows a byte of zero: characters 2 and 4 of it are A
*> and B, and Q stored into the last makes NA AByQ.
*> WHY IT CAN FAIL. A formal parameter laid over the bytes shows a zero
*> byte as its first character, and the store of AB is one character.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9854.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NA PIC N(4) VALUE N"wxyz".
PROCEDURE DIVISION.
P1.
    CALL "PB9854SA" USING NA.
    DISPLAY "2 " NA.
    CALL "PB9854SG" USING NA.
    DISPLAY "4 " NA.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9854SA.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC X(4).
PROCEDURE DIVISION USING X.
P1.
    DISPLAY "1 " X.
    MOVE "AB" TO X(1:2).
    GOBACK.
END PROGRAM PB9854SA.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9854SG.
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 C PIC X OCCURS 8.
PROCEDURE DIVISION USING G.
P1.
    DISPLAY "3 " C(2) C(4).
    MOVE "Q" TO C(8).
    GOBACK.
END PROGRAM PB9854SG.
END PROGRAM PB9854.
