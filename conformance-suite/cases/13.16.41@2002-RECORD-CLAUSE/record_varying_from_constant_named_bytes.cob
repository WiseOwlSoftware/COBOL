*>--- conformance-case
*> id: record_varying_from_constant_named_bytes
*> rules: [2002-SR-13.9.2-2, 2014-SR-13.10.2-2, 2002-FMT-13.16.41.1,
*>    2014-FMT-13.18.43.1]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
*> 2002 13.16.41.1 and 2014 13.18.43.1 format 2: RECORD IS VARYING IN SIZE [ [ FROM integer-2 ] [ TO integer-3 ]
*> CHARACTERS ], FROM an optional word. BYTES is a user-defined word before COBOL-2023, and 2002 13.9.2 SR2 (2014
*> 13.10.2 SR2) lets a constant-name stand for an integer: the records have 2 to 6 characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. RECVBC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "recvbc.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE BYTES TO 6 CHARACTERS DEPENDING ON L.
01 R1 PIC X(2).
01 R2 PIC X(6).
WORKING-STORAGE SECTION.
01 BYTES CONSTANT AS 2.
01 L PIC 99.
01 L-X PIC XX.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE 4 TO L MOVE "abcdef" TO R2 WRITE R2
    CLOSE F MOVE 0 TO L OPEN INPUT F
    READ F MOVE L TO L-X DISPLAY L-X
    CLOSE F
    STOP RUN.
