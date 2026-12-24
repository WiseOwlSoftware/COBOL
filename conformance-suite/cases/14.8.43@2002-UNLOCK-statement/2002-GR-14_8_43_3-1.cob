*>--- conformance-case
*> id: 2002-GR-14_8_43_3-1
*> rules: [2002-GR-14.8.43.3-1, 2014-FMT-14.9.43.1, 2014-GR-14.9.43.3-1, GR-14.9.47.4-1]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.43.3 GR1: "Any record locks associated with the file connector referenced by file-name-1 are released by
*> the execution of the UNLOCK statement. The presence or absence of any record locks does not affect the success of the
*> execution of the UNLOCK statement". F1 locks two records. Its UNLOCK statement before that has status 00. The UNLOCK
*> statement of F2, which holds no lock, releases none of F1: F2 still reads both records with status 51. §2002:9.1.12.7
*> GR1: "The input-output statement is unsuccessful due to an attempt to access a record that is currently locked by
*> another file connector". The UNLOCK statement of F1 releases both.
*> A compiler that releases the locks of the file and not of the file connector displays 00 00 on the third line. One
*> that releases one lock or none displays 51 on the last. One that makes the statement unsuccessful when no lock is
*> held displays another status on the first. BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of their own
*> (§2002:9.1.15).
*> The later texts have the same rule: §2014:14.9.43.3 GR1, §2023:14.9.47.4 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKUNL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "LKUNL.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "LKUNL.DAT" ORGANIZATION IS RELATIVE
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
01 L PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE 1 TO K1 MOVE "ONE " TO R1 WRITE R1 END-WRITE
    MOVE 2 TO K1 MOVE "TWO " TO R1 WRITE R1 END-WRITE
    CLOSE F1
    OPEN I-O F1
    OPEN I-O F2
    UNLOCK F1 RECORDS
    DISPLAY "NO LOCKS HELD " S1
    MOVE 1 TO K1 READ F1 WITH LOCK END-READ
    MOVE 2 TO K1 READ F1 WITH LOCK END-READ
    PERFORM PROBE
    UNLOCK F2
    PERFORM PROBE
    UNLOCK F1 RECORDS
    DISPLAY "LOCKS HELD    " S1
    PERFORM PROBE
    CLOSE F1
    CLOSE F2
    STOP RUN.
PROBE.
    MOVE SPACES TO L
    MOVE 1 TO K2 READ F2 END-READ
    MOVE S2 TO L (1:2)
    MOVE 2 TO K2 READ F2 END-READ
    MOVE S2 TO L (4:2)
    DISPLAY "OTHER READS   " L.
