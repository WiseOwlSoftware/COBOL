*>--- conformance-case
*> id: rollback_without_a_clause_keeps_a_file_and_its_lock
*> rules: [GR-14.9.36.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.36.4 GR1: "If this statement is executed when there is no active APPLY COMMIT clause, then it has the same
*> effect as a CONTINUE statement with no additional phrases." No unit of the run unit has the clause.
*> F and G are two file connectors of one physical file. F replaces OLD1 by NEW1 and holds the lock of the record, so the
*> READ of G gives 51 (§2023:9.1.13.8). It gives 51 after the ROLLBACK too, and 00 only when F is closed, with NEW1.
*> F is still open after the ROLLBACK: its CLOSE gives 00.
*> Fails if ROLLBACK acts on every open file: releases its record locks, closes it or takes its changes back.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBNOCL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rbnocl.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KF
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER FILE STATUS IS FS.
    SELECT G ASSIGN TO "rbnocl.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KG
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER FILE STATUS IS GS.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
FD G.
01 G-REC PIC X(4).
WORKING-STORAGE SECTION.
01 KF PIC 9 VALUE 1.
01 KG PIC 9 VALUE 1.
01 FS PIC XX.
01 GS PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    WRITE F-REC FROM "OLD1"
    CLOSE F
    OPEN I-O F
    OPEN INPUT G
    READ F
    REWRITE F-REC FROM "NEW1" WITH LOCK
    DISPLAY "REWRITE " FS
    READ G
    DISPLAY "BEFORE " GS
    MOVE "XX" TO FS GS
    ROLLBACK
    READ G
    DISPLAY "AFTER " GS
    CLOSE F
    DISPLAY "CLOSE " FS
    READ G
    DISPLAY "CLOSED " GS " " G-REC
    CLOSE G
    STOP RUN.
