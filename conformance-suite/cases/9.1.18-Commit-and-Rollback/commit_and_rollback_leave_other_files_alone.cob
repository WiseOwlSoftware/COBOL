*>--- conformance-case
*> id: commit_and_rollback_leave_other_files_alone
*> rules: [GR-9.1.16-p7, GR-9.1.16-p8, GR-9.1.18.3-p1, GR-9.1.18.4-p1, GR-12.4.6.3.4-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7]
*> source-format: free
*>---
*> §2023:9.1.16: "A COMMIT statement releases all record locks for files subject to commit and rollback"; a ROLLBACK
*> statement the same. §2023:9.1.18.3: "The commit also releases all record locks for the files to which it applies."
*> §2023:9.1.18.4: "The ROLLBACK statement is used to restore files and data items subject to APPLY COMMIT clauses".
*> The APPLY COMMIT clause names the file F and the item W. P is another file, and Q a second file connector of P's
*> physical file. P locks its record 1. READ Q has the status 51 before COMMIT, after COMMIT and after ROLLBACK: the
*> lock of P stays. Between the two, OLD is replaced by NEW in the records of F and of P and in W. ROLLBACK takes the
*> change back in F and W; in P it stays, as READ Q shows once UNLOCK has released the lock.
*> Fails if COMMIT or ROLLBACK releases the record locks of every file of the run unit, or if ROLLBACK takes back the
*> changes of a file without an APPLY COMMIT clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMTOTHER.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "CMTOTHF.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KF
        SHARING WITH ALL OTHER.
    SELECT P ASSIGN TO "CMTOTHP.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KP
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT Q ASSIGN TO "CMTOTHP.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS KQ
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS SQ.
I-O-CONTROL.
    APPLY COMMIT ON F W.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
FD P.
01 P-REC PIC X(3).
FD Q.
01 Q-REC PIC X(3).
WORKING-STORAGE SECTION.
01 W PIC X(3) VALUE "OLD".
01 KF PIC 9 VALUE 1.
01 KP PIC 9 VALUE 1.
01 KQ PIC 9 VALUE 1.
01 SQ PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F P
    MOVE "OLD" TO F-REC P-REC
    WRITE F-REC
    WRITE P-REC
    CLOSE F P
    OPEN I-O F P
    OPEN INPUT Q
    READ P WITH LOCK
    READ Q
    DISPLAY "LOCKED " SQ
    COMMIT
    READ Q
    DISPLAY "AFTER COMMIT " SQ
    MOVE "NEW" TO F-REC P-REC W
    REWRITE F-REC
    REWRITE P-REC WITH LOCK
    ROLLBACK
    READ Q
    DISPLAY "AFTER ROLLBACK " SQ
    READ F
    DISPLAY "F " F-REC ", W " W
    UNLOCK P
    READ Q
    DISPLAY "UNLOCKED " SQ ", P " Q-REC
    CLOSE F P Q
    STOP RUN.
