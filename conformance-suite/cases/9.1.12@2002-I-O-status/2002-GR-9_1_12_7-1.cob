*>--- conformance-case
*> id: 2002-GR-9_1_12_7-1
*> rules: [2002-GR-9.1.12.7-1, 2014-GR-9.1.12.7-1, GR-9.1.13.8-1]
*> accept: {from: 2002}
*> requires: [A.3-31, A.3-32, A.3-35, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.12.7 GR1: "I-O status = 51. The input-output statement is unsuccessful due to an attempt to access a record
*> that is currently locked by another file connector." Two file connectors of one run unit are associated with the same
*> relative file. The first holds the lock of record 1; READ, REWRITE and DELETE of that record through the second give
*> 51. After the first is closed, the second reads the record as it was. A compiler that lets one of the three
*> statements through gives 00 there, or the last line shows TWO or no record.
*> The later texts have the same rule: §2014:9.1.12.7 GR1, §2023:9.1.13.8 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCK51.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "LOCK51"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS SW.
    SELECT FA ASSIGN TO "LOCK51"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KA
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS SA.
    SELECT FB ASSIGN TO "LOCK51"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS KB
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD  FW.
01  RW PIC X(4).
FD  FA.
01  RA PIC X(4).
FD  FB.
01  RB PIC X(4).
WORKING-STORAGE SECTION.
01  SW PIC XX VALUE "??".
01  KA PIC 9(4).
01  SA PIC XX VALUE "??".
01  KB PIC 9(4).
01  SB PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT FW
    MOVE "ONE " TO RW
    WRITE RW
    CLOSE FW
    OPEN I-O FA
    OPEN I-O FB
    MOVE 1 TO KA
    READ FA WITH LOCK
    DISPLAY "A LOCKS " SA
    MOVE 1 TO KB
    READ FB
    DISPLAY "B READS " SB
    MOVE "TWO " TO RB
    REWRITE RB
    DISPLAY "B REWRITES " SB
    DELETE FB RECORD
    DISPLAY "B DELETES " SB
    CLOSE FA
    READ FB
    DISPLAY "A CLOSED, B READS " SB " " RB
    CLOSE FB
    STOP RUN.
