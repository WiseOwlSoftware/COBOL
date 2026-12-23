*>--- conformance-case
*> id: record_varying_bytes_alone
*> rules: [FMT-13.18.43.2, SR-13.18.43.3-2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> 13.18.43.2 format 2: the FROM and TO phrases are optional, and 13.18.43.3 SR2: "The words BYTES and CHARACTERS are
*> synonymous and may be used interchangeably."
IDENTIFICATION DIVISION.
PROGRAM-ID. RECVB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "recvb.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE BYTES DEPENDING ON L.
01 R1 PIC X(2).
01 R2 PIC X(6).
WORKING-STORAGE SECTION.
01 L PIC 99.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE 4 TO L MOVE "abcdef" TO R2 WRITE R2
    MOVE 2 TO L MOVE "zz" TO R1 WRITE R1
    CLOSE F MOVE 0 TO L OPEN INPUT F
    READ F DISPLAY L
    READ F DISPLAY L
    CLOSE F
    STOP RUN.
