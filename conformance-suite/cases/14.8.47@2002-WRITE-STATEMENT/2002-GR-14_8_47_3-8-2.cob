*>--- conformance-case
*> id: 2002-GR-14_8_47_3-8-2
*> rules: [2002-GR-14.8.47.3-8, 2014-GR-14.9.47.3-9, GR-14.9.51.4-11, 2002-GR-14.8.47.3-7, 2014-GR-14.9.47.3-8, GR-14.9.51.4-10,
*>    2014-GR-14.9.47.3-26, GR-14.9.51.4-29]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*>---
*> §2002:14.8.47.3 GR8: "If record locks have an effect for the write file connector and the WITH LOCK phrase is
*> specified, the record lock associated with the record written is set when the execution of the WRITE statement is
*> successful." F1 writes one record WITH LOCK and one without the phrase. A second file connector, F2, then reads them:
*> the first has status 51, the second 00. §2002:9.1.12.7 GR1: "The input-output statement is unsuccessful due to an
*> attempt to access a record that is currently locked by another file connector". After F1 has released its locks F2
*> reads the first record too. A second WRITE of record 1 WITH LOCK is unsuccessful, status 22, so it sets no lock: F2
*> reads record 1 again. A compiler that sets the lock before it writes, and keeps it, displays 51 there.
*> A compiler that ignores the phrase displays 00 for READ 1. One that locks every record written displays 51 for READ
*> 2. BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of their own (§2002:9.1.15).
*> The later texts have the same rule: §2014:14.9.47.3 GR9, §2023:14.9.51.4 GR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKWRITE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "LKWRITE.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "LKWRITE.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K2 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1 BLOCK CONTAINS 1 RECORDS.
01 R1 PIC X(4).
FD F2 BLOCK CONTAINS 1 RECORDS.
01 R2 PIC X(4).
WORKING-STORAGE SECTION.
01 K1 PIC 9(4).
01 K2 PIC 9(4).
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    CLOSE F1
    OPEN I-O F1
    OPEN I-O F2
    MOVE 1 TO K1 MOVE "LOCK" TO R1 WRITE R1 WITH LOCK END-WRITE
    DISPLAY "WRITE WITH LOCK " S1
    MOVE 2 TO K1 MOVE "FREE" TO R1 WRITE R1 END-WRITE
    DISPLAY "WRITE           " S1
    MOVE 1 TO K2 READ F2 END-READ
    DISPLAY "READ 1 " S2
    MOVE 2 TO K2 READ F2 END-READ
    DISPLAY "READ 2 " S2 " " R2
    UNLOCK F1 RECORDS
    MOVE 1 TO K2 READ F2 END-READ
    DISPLAY "READ 1 " S2 " " R2
    MOVE 1 TO K1 MOVE "LATE" TO R1
    WRITE R1 WITH LOCK INVALID KEY DISPLAY "INVALID KEY " S1 END-WRITE
    MOVE SPACES TO R2
    MOVE 1 TO K2 READ F2 END-READ
    DISPLAY "READ 1 " S2 " " R2
    CLOSE F1
    CLOSE F2
    STOP RUN.
