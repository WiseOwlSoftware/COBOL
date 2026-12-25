*>--- conformance-case
*> id: 2002-GR-14_8_33_3-10-2
*> rules: [2002-GR-14.8.33.3-10, 2014-GR-14.9.33.3-10, GR-14.9.35.4-11,
*>    2002-FMT-14.8.33.1]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.7]
*> source-format: free
*>---
*> §2002:14.8.33.3 GR10: "If the RETRY phrase is not specified or the record is not successfully rewritten as specified
*> by the RETRY phrase, the record operation conflict condition exists". §2002:14.8.33.3 GR10a: "The file position
*> indicator is unchanged". §2002:14.8.33.3 GR10b: "A value is placed into the I-O status associated with the rewrite
*> file connector to indicate the record operation conflict condition". §2002:14.8.33.3 GR10c: "The REWRITE statement is
*> unsuccessful". F1 holds the lock on record 2. The REWRITE statements of F2 for that record, without and with the
*> RETRY phrase, have status 51. §2002:9.1.12.7 GR1: "The input-output statement is unsuccessful due to an attempt to
*> access a record that is currently locked by another file connector". The next READ NEXT statement of F2 gives record
*> 2 with its old content. After F1 has released the lock the REWRITE statement is successful.
*> A compiler that rewrites the locked record displays 00 on the second line and XXXXX on the fourth. One that moves the
*> file position indicator displays THREE there. BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of their
*> own (§2002:9.1.15).
*> The later texts have the same rule: §2014:14.9.33.3 GR10, §2023:14.9.35.4 GR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKREW.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "LKREW.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "LKREW.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K2 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1 BLOCK CONTAINS 1 RECORDS.
01 R1 PIC X(5).
FD F2 BLOCK CONTAINS 1 RECORDS.
01 R2 PIC X(5).
WORKING-STORAGE SECTION.
01 K1 PIC 9(4).
01 K2 PIC 9(4).
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE 1 TO K1 MOVE "ONE  " TO R1 WRITE R1 END-WRITE
    MOVE 2 TO K1 MOVE "TWO  " TO R1 WRITE R1 END-WRITE
    MOVE 3 TO K1 MOVE "THREE" TO R1 WRITE R1 END-WRITE
    CLOSE F1
    OPEN I-O F1
    OPEN I-O F2
    MOVE 2 TO K1 READ F1 WITH LOCK END-READ
    READ F2 NEXT RECORD END-READ
    DISPLAY "READ 1    " S2 " " R2
    MOVE 2 TO K2 MOVE "XXXXX" TO R2 REWRITE R2 END-REWRITE
    DISPLAY "REWRITE   " S2
    MOVE 2 TO K2 REWRITE R2 RETRY 1 TIMES END-REWRITE
    DISPLAY "RETRY     " S2
    UNLOCK F1
    READ F2 NEXT RECORD END-READ
    DISPLAY "READ NEXT " S2 " " R2
    MOVE 2 TO K2 MOVE "NEW  " TO R2 REWRITE R2 END-REWRITE
    DISPLAY "REWRITE   " S2
    MOVE 2 TO K1 READ F1 END-READ
    DISPLAY "READ 2    " S1 " " R1
    CLOSE F1
    CLOSE F2
    STOP RUN.
