*>--- conformance-case
*> id: 2002-GR-12_3_4_8_3-6
*> rules: [2002-GR-12.3.4.8.3-6, 2014-GR-12.4.4.8.3-6, GR-12.4.5.9.4-6, 2002-FMT-12.3.4.8.1, 2014-FMT-12.4.4.8.1]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*>---
*> §2002:12.3.4.8.3 GR6: "Single record locking is specified explicitly by the LOCK ON phrase without the MULTIPLE
*> phrase and implicitly when the LOCK MODE clause is specified with the LOCK ON phrase omitted. Single record locking
*> allows only one record of a file to be locked at a given time through a single file connector. Execution of any I-O
*> statement except START releases any previously locked record in that file for that file connector". F1 has LOCK MODE
*> IS AUTOMATIC and no LOCK ON phrase. A second file connector, F2, reads the records after statements of F1: status 51
*> says that F1 holds the lock. §2002:9.1.12.7 GR1: "The input-output statement is unsuccessful due to an attempt to
*> access a record that is currently locked by another file connector".
*> A compiler that keeps the first lock when F1 reads the second record displays 51 on the second line. One that
*> releases the lock at the START statement displays 00 on the fourth. One that sets no lock displays 00 on every line.
*> BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of their own (§2002:9.1.15).
*> The later texts have the same rule: §2014:12.4.4.8.3 GR6, §2023:12.4.5.9.4 GR6.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCKSGL2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "LOCKSGL2.DAT"
        ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS K1 SHARING WITH ALL OTHER
        LOCK MODE IS AUTOMATIC FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "LOCKSGL2.DAT"
        ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS K2 SHARING WITH ALL OTHER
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
    MOVE 1 TO K1 MOVE "REC1" TO R1 WRITE R1 END-WRITE
    MOVE 2 TO K1 MOVE "REC2" TO R1 WRITE R1 END-WRITE
    MOVE 3 TO K1 MOVE "REC3" TO R1 WRITE R1 END-WRITE
    CLOSE F1
    OPEN INPUT F1 OPEN INPUT F2
    MOVE 1 TO K1 READ F1 END-READ
    PERFORM PROBE-1
    MOVE 2 TO K1 READ F1 END-READ
    PERFORM PROBE-1
    PERFORM PROBE-2
    MOVE 3 TO K1 START F1 KEY IS EQUAL TO K1 END-START
    PERFORM PROBE-2
    CLOSE F1
    PERFORM PROBE-2
    CLOSE F2
    STOP RUN.
PROBE-1.
    MOVE 1 TO K2 READ F2 END-READ
    DISPLAY "RECORD 1 " S2.
PROBE-2.
    MOVE 2 TO K2 READ F2 END-READ
    DISPLAY "RECORD 2 " S2.
