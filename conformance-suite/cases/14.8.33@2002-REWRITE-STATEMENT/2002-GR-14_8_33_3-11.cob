*>--- conformance-case
*> id: 2002-GR-14_8_33_3-11
*> rules: [2002-GR-14.8.33.3-11, 2014-GR-14.9.33.3-11, GR-14.9.35.4-12,
*>    2002-FMT-14.8.33.1, 2002-SR-14.8.33.2-5, 2014-SR-14.9.33.2-4, SR-14.9.35.3-4,
*>    2002-GR-12.3.4.8.3-6, 2014-GR-12.4.4.8.3-6, GR-12.4.5.9.4-6]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.7]
*> source-format: free
*>---
*> §2002:14.8.33.3 GR11a1: "If that file connector holds a record lock on the record to be logically replaced, that lock
*> is released at completion unless the WITH LOCK phrase is specified". §2002:14.8.33.3 GR11a2: "If that file connector
*> holds a record lock on a record other than the one to be logically replaced, that lock is released at the beginning".
*> §2002:14.8.33.3 GR11b: "that record lock is released at completion only when the WITH NO LOCK phrase is specified and
*> the record to be logically replaced was already locked by that file connector". §2002:14.8.33.3 GR11c: "If the WITH
*> LOCK phrase is specified, the record lock associated with the record to be replaced is set at completion". F1 has
*> single record locking and F3 multiple record locking. After each REWRITE statement a third file connector, F2, reads
*> the two records, and each line gives its two statuses. §2002:9.1.12.7 GR1: "The input-output statement is
*> unsuccessful due to an attempt to access a record that is currently locked by another file connector".
*> A compiler that keeps the lock after SINGLE REWRITE or SINGLE OTHER REC displays 51 first there. One that sets none
*> for WITH LOCK, or releases the lock of MULTIPLE REWRITE, displays 00 first. One that ignores WITH NO LOCK displays 51
*> on the last line. BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of their own (§2002:9.1.15).
*> The later texts have the same rule: §2014:14.9.33.3 GR11, §2023:14.9.35.4 GR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKREWLK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "LKREWLK.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL WITH LOCK ON RECORD FILE STATUS IS S1.
    SELECT F3 ASSIGN TO "LKREWLK.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "LKREWLK.DAT" ORGANIZATION IS RELATIVE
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
01 W PIC X(16).
01 L PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE 1 TO K1 MOVE "ONE " TO R1 WRITE R1 END-WRITE
    MOVE 2 TO K1 MOVE "TWO " TO R1 WRITE R1 END-WRITE
    CLOSE F1
    OPEN I-O F1
    OPEN I-O F2
    MOVE 1 TO K1 READ F1 WITH LOCK END-READ
    MOVE "SINGLE READ LOCK" TO W PERFORM PROBE
    MOVE "NEW1" TO R1 REWRITE R1 END-REWRITE
    MOVE "SINGLE REWRITE" TO W PERFORM PROBE
    MOVE "NEW2" TO R1 REWRITE R1 WITH LOCK END-REWRITE
    MOVE "SINGLE WITH LOCK" TO W PERFORM PROBE
    MOVE 2 TO K1 MOVE "NEW3" TO R1 REWRITE R1 END-REWRITE
    MOVE "SINGLE OTHER REC" TO W PERFORM PROBE
    CLOSE F1
    OPEN I-O F3
    MOVE 1 TO K1 READ F3 WITH LOCK END-READ
    MOVE "NEW4" TO R3 REWRITE R3 END-REWRITE
    MOVE "MULTIPLE REWRITE" TO W PERFORM PROBE
    MOVE "NEW5" TO R3 REWRITE R3 WITH NO LOCK END-REWRITE
    MOVE "MULTIPLE NO LOCK" TO W PERFORM PROBE
    MOVE "NEW6" TO R3 REWRITE R3 LOCK END-REWRITE
    MOVE "MULTIPLE LOCK" TO W PERFORM PROBE
    MOVE "NEW7" TO R3 REWRITE R3 NO LOCK END-REWRITE
    MOVE "MULTIPLE NO" TO W PERFORM PROBE
    CLOSE F3
    CLOSE F2
    STOP RUN.
PROBE.
    MOVE SPACES TO L
    MOVE 1 TO K2 READ F2 END-READ
    MOVE S2 TO L (1:2)
    MOVE 2 TO K2 READ F2 END-READ
    MOVE S2 TO L (4:2)
    DISPLAY W " " L.
