*>--- conformance-case
*> id: 2002-GR-14_8_29_3-10
*> rules: [2002-GR-14.8.29.3-10, 2014-GR-14.9.29.3-11, GR-14.9.30.4-11, GR-9.1.3-p2,
*>    2002-GR-9.1.3-p2, 2014-GR-9.1.3-p2, 2002-SR-14.8.29.2-5]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*>---
*> §2002:14.8.29.3 GR10a: "If single record locking is specified for the file connector associated with file-name-1, any
*> prior record lock associated with that file connector is released by the execution of the READ statement".
*> §2002:14.8.29.3 GR10b: "If multiple record locking is specified for the file connector associated with file-name-1,
*> no record locks are released, except when the NO LOCK phrase is specified and the record accessed was already locked
*> by that file connector". §2002:14.8.29.3 GR10c: "If the lock mode is automatic, the record lock associated with a
*> successfully accessed record is set". §2002:14.8.29.3 GR10d: "If lock mode is manual, the record lock associated with
*> a successfully accessed record is set only if the LOCK phrase is specified on the READ statement". F1 has multiple
*> locking in manual mode, F3 single locking in automatic mode. After their READ statements a second file connector, F2,
*> reads the three records, and each line gives its three statuses. §2002:9.1.12.7 GR1: "The input-output statement is
*> unsuccessful due to an attempt to access a record that is currently locked by another file connector".
*> MULTIPLE: a compiler that releases the first lock at the later READ statements displays 00 first, and one that locks
*> the record read without the LOCK phrase displays 51 second. NO LOCK: one that keeps the lock displays 51 first.
*> SINGLE 1: one that sets no lock in automatic mode displays 00 first. SINGLE 2: one that keeps the prior lock displays
*> 51 first. BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of their own (§2002:9.1.15).
*> The later texts have the same rule: §2014:14.9.29.3 GR11, §2023:14.9.30.4 GR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKREAD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "LKREAD.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS FILE STATUS IS S1.
    SELECT F3 ASSIGN TO "LKREAD.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS AUTOMATIC FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "LKREAD.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K2 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1 BLOCK CONTAINS 1 RECORDS.
01 R1 PIC X(4).
FD F3 BLOCK CONTAINS 1 RECORDS.
01 R3 PIC X(4).
FD F2 BLOCK CONTAINS 1 RECORDS.
01 R2 PIC X(4).
WORKING-STORAGE SECTION.
01 K1 PIC 9(4).
01 K2 PIC 9(4).
01 S1 PIC XX.
01 S2 PIC XX.
01 L PIC X(12).
01 W PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    PERFORM VARYING K1 FROM 1 BY 1 UNTIL K1 > 3
        MOVE "DATA" TO R1
        WRITE R1 END-WRITE
    END-PERFORM
    CLOSE F1
    OPEN I-O F1
    OPEN I-O F2
    MOVE 1 TO K1 READ F1 WITH LOCK END-READ
    MOVE 2 TO K1 READ F1 END-READ
    MOVE 3 TO K1 READ F1 WITH LOCK END-READ
    MOVE "MULTIPLE" TO W
    PERFORM PROBE
    MOVE 1 TO K1 READ F1 WITH NO LOCK END-READ
    MOVE "NO LOCK" TO W
    PERFORM PROBE
    CLOSE F1
    OPEN I-O F3
    MOVE 1 TO K1 READ F3 END-READ
    MOVE "SINGLE 1" TO W
    PERFORM PROBE
    MOVE 2 TO K1 READ F3 END-READ
    MOVE "SINGLE 2" TO W
    PERFORM PROBE
    CLOSE F3
    CLOSE F2
    STOP RUN.
PROBE.
    MOVE SPACES TO L
    MOVE 1 TO K2 READ F2 END-READ
    MOVE S2 TO L (1:2)
    MOVE 2 TO K2 READ F2 END-READ
    MOVE S2 TO L (4:2)
    MOVE 3 TO K2 READ F2 END-READ
    MOVE S2 TO L (7:2)
    DISPLAY W " " L.
