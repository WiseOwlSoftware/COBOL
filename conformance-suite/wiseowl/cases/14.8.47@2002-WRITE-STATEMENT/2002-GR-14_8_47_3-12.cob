*>--- conformance-case
*> id: 2002-GR-14_8_47_3-12
*> rules: [2002-GR-14.8.47.3-12, 2002-GR-14.8.33.3-15]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.47.3 GR12: "the content of the bytes that extend beyond the end of record-name-1 are undefined".
*> §2002:14.8.33.3 GR15: "the content of the bytes that extend beyond the end of record-name-1 are undefined". WiseOwl
*> COBOL's determination (docs/CONFORMANCE.md D-WRT1): the bytes beyond the record are those of the record area, which
*> the record descriptions of the file share. A WRITE and a REWRITE of the record of 5 characters each send 10, and the
*> last 5 are those the longer description put there. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRTPAST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "WRTPAST.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS WS-KEY.
DATA DIVISION.
FILE SECTION.
FD  F RECORD CONTAINS 10 CHARACTERS.
01  R-SHORT PIC X(5).
01  R-LONG PIC X(10).
WORKING-STORAGE SECTION.
01  WS-KEY PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F
    MOVE "ZZZZZ12345" TO R-LONG
    MOVE "WRITE" TO R-SHORT
    WRITE R-SHORT INVALID KEY DISPLAY "INVALID" END-WRITE
    CLOSE F
    PERFORM SHOW-IT
    OPEN I-O F
    READ F INVALID KEY DISPLAY "NO RECORD" END-READ
    MOVE "YYYYY67890" TO R-LONG
    MOVE "AGAIN" TO R-SHORT
    REWRITE R-SHORT INVALID KEY DISPLAY "INVALID" END-REWRITE
    CLOSE F
    PERFORM SHOW-IT
    STOP RUN.
SHOW-IT.
    OPEN INPUT F
    READ F INVALID KEY DISPLAY "NO RECORD" END-READ
    DISPLAY R-LONG
    CLOSE F.
