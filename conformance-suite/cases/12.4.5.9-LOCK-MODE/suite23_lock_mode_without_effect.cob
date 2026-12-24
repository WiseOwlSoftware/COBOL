*>--- conformance-case
*> id: suite23_lock_mode_without_effect
*> rules: [GR-12.4.5.9.4-3]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.9.4 GR3: "If a physical file is open in the sharing with no other mode, the LOCK MODE clause has no
*> effect. Otherwise, the LOCK MODE clause has the effects described in the General rules that follow."
*> One of those effects is that READ ... WITH LOCK obtains a lock, within a maximum number that an implementor states
*> (GR7). The file FN has the clause with MANUAL and LOCK ON MULTIPLE RECORDS and is opened SHARING WITH NO OTHER:
*> 9000 records are read WITH LOCK and each READ sets 00, since no lock is counted. The same file is then opened
*> through FN SHARING WITH ALL OTHER: now the clause has its effect, and the connector FO is refused the record 1 that
*> FN has read WITH LOCK (51, §2023:9.1.13.8), but is not refused the record 2.
*> Every FD has one record in a block, because an implementor may lock the block of a record (§2023:9.1.16).
*> Fails if the clause sets locks, and with them a maximum, in the first mode, or if it has no effect in the second one.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LNOE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FN ASSIGN TO "S23LNOE.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM
        FILE STATUS IS ST LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
    SELECT FO ASSIGN TO "S23LNOE.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM
        FILE STATUS IS ST LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
DATA DIVISION.
FILE SECTION.
FD FN BLOCK CONTAINS 1 RECORDS.
01 N-REC PIC 9(4).
FD FO BLOCK CONTAINS 1 RECORDS.
01 O-REC PIC 9(4).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 NUM PIC 9(4) VALUE 0.
01 GOOD PIC 9(4) VALUE 0.
01 GOOD-E PIC ZZZ9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT SHARING WITH ALL OTHER FN
    PERFORM VARYING NUM FROM 1 BY 1 UNTIL NUM > 9000
        MOVE NUM TO N-REC
        WRITE N-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    END-PERFORM
    CLOSE FN
    OPEN I-O SHARING WITH NO OTHER FN
    DISPLAY "NO OTHER " ST
    PERFORM VARYING NUM FROM 1 BY 1 UNTIL NUM > 9000
        READ FN WITH LOCK INVALID KEY DISPLAY "NOT FOUND" END-READ
        IF ST = "00" AND N-REC = NUM
            ADD 1 TO GOOD
        END-IF
    END-PERFORM
    MOVE GOOD TO GOOD-E
    DISPLAY "READS WITH 00 " GOOD-E
    MOVE 1 TO NUM
    MOVE 1111 TO N-REC
    REWRITE N-REC INVALID KEY DISPLAY "NOT FOUND" END-REWRITE
    DISPLAY "REWRITE " ST
    CLOSE FN
    OPEN I-O SHARING WITH ALL OTHER FN
    OPEN I-O SHARING WITH ALL OTHER FO
    DISPLAY "ALL OTHER " ST
    READ FN WITH LOCK INVALID KEY DISPLAY "NOT FOUND" END-READ
    READ FO WITH LOCK INVALID KEY DISPLAY "NOT FOUND" END-READ
    DISPLAY "RECORD 1, FO " ST
    MOVE 2 TO NUM
    READ FO WITH LOCK INVALID KEY DISPLAY "NOT FOUND" END-READ
    DISPLAY "RECORD 2, FO " ST
    CLOSE FN FO
    STOP RUN.
