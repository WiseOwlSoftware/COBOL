*>--- conformance-case
*> id: sort_keeps_the_bytes_of_an_unknown_pointer_token
*> rules: [GR-13.18.60.4-9, DOC-A.1-212, DOC-A.1-216]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4838. A file carries a pointer and a message tag as the 8-position
*> token of DOC-A.1-216 and DOC-A.1-212 (docs/conformance): the sizes and the
*> bytes are ours, not the standard's. A record whose pointer bytes this run
*> unit did not produce crosses the sort byte for byte, and its pointer is not
*> NULL. The portable part is sort-using-giving-record-with-managed-slots.
IDENTIFICATION DIVISION.
PROGRAM-ID. SORTTOKEN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IN-F ASSIGN TO "sorttoken.in" ORGANIZATION SEQUENTIAL.
    SELECT OUT-F ASSIGN TO "sorttoken.out" ORGANIZATION SEQUENTIAL.
    SELECT RAW-F ASSIGN TO "sorttoken.in" ORGANIZATION SEQUENTIAL.
    SELECT RAW-OUT ASSIGN TO "sorttoken.out" ORGANIZATION SEQUENTIAL.
    SELECT SF ASSIGN TO "sorttoken.wrk".
DATA DIVISION.
FILE SECTION.
FD IN-F.
01 IN-REC TYPE T-REC.
FD OUT-F.
01 OUT-REC TYPE T-REC.
FD RAW-F.
01 RAW-REC.
   05 RAW-KEY PIC X(2).
   05 RAW-PTR PIC X(8).
   05 RAW-TAG PIC X(8).
FD RAW-OUT.
01 RAW-OUT-REC PIC X(18).
SD SF.
01 SREC TYPE T-REC.
WORKING-STORAGE SECTION.
01 T-REC IS TYPEDEF STRONG.
   05 SKEY PIC 9(2).
   05 SPTR USAGE POINTER.
   05 STAG USAGE MESSAGE-TAG.
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT RAW-F
    MOVE "05" TO RAW-KEY
    MOVE X"7F00000000000001" TO RAW-PTR
    MOVE X"0000000000000000" TO RAW-TAG
    WRITE RAW-REC
    CLOSE RAW-F
    SORT SF ON ASCENDING KEY SKEY OF SREC
        USING IN-F GIVING OUT-F
    OPEN INPUT RAW-OUT
    READ RAW-OUT
    IF RAW-OUT-REC = "05" & X"7F00000000000001" & X"0000000000000000"
        DISPLAY "BYTES KEPT"
    ELSE
        DISPLAY "BYTES CHANGED"
    END-IF
    CLOSE RAW-OUT
    OPEN INPUT OUT-F
    READ OUT-F
    IF SPTR OF OUT-REC = NULL
        DISPLAY "FOREIGN NULL"
    ELSE
        DISPLAY "FOREIGN NOT NULL"
    END-IF
    CLOSE OUT-F
    STOP RUN.
