*>--- conformance-case
*> id: retry_forever_on_a_record_of_the_own_run_unit
*> rules: [GR-9.1.13.8-2, 2014-GR-9.1.12.7-2, 2002-GR-9.1.12.7-2,
*>    DOC-A.1-109, 2014-DOC-A.1-100]
*> accept: {from: 2002}
*> requires: [A.3-31, A.3-32, A.3-35, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: "I-O status = 52. The input-output statement is unsuccessful due to a deadlock. The implementor shall
*> specify under what conditions a deadlock is detected." (§2023:9.1.13.8 GR2, §2014:9.1.12.7 GR2, §2002:9.1.12.7 GR2)
*> A conforming implementation that detects none here waits for ever. WiseOwl detects one when RETRY FOREVER waits for
*> a record that another file connector of the same run unit has locked (docs/CONFORMANCE.md DOC-A.1-109). P locks
*> record 1 of a relative file, and Q's REWRITE, DELETE and READ of it with RETRY FOREVER each end with 52. S locks
*> the first record of a sequential file, and T's READ NEXT ends the same way. After the locks are released the
*> statements succeed, so 52 changed nothing.
IDENTIFICATION DIVISION.
PROGRAM-ID. RFVREC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT P ASSIGN TO "rfvrecr.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS RK
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
    SELECT Q ASSIGN TO "rfvrecr.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS RK
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
    SELECT S ASSIGN TO "rfvrecs.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
    SELECT T ASSIGN TO "rfvrecs.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD P.
01 P-REC PIC X(5).
FD Q.
01 Q-REC PIC X(5).
FD S.
01 S-REC PIC X(5).
FD T.
01 T-REC PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 RK PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT P
    MOVE "RRRRR" TO P-REC
    WRITE P-REC
    CLOSE P
    OPEN I-O P
    OPEN I-O Q
    READ P WITH LOCK
    DISPLAY "LOCKED " ST
    MOVE "QQQQQ" TO Q-REC
    REWRITE Q-REC RETRY FOREVER
    DISPLAY "REWRITE " ST
    DELETE Q RECORD RETRY FOREVER
    DISPLAY "DELETE " ST
    READ Q RETRY FOREVER
    DISPLAY "READ " ST
    UNLOCK P RECORDS
    READ Q RETRY FOREVER
    DISPLAY "READ " ST " " Q-REC
    CLOSE P Q
    OPEN OUTPUT S
    MOVE "SSSSS" TO S-REC
    WRITE S-REC
    CLOSE S
    OPEN INPUT S
    OPEN INPUT T
    READ S NEXT RECORD WITH LOCK
    DISPLAY "LOCKED " ST
    READ T NEXT RECORD RETRY FOREVER
    DISPLAY "READ NEXT " ST
    UNLOCK S RECORDS
    READ T NEXT RECORD RETRY FOREVER
    DISPLAY "READ NEXT " ST " " T-REC
    CLOSE S T
    STOP RUN.
