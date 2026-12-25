*>--- conformance-case
*> id: file_lock_of_a_closed_file_ends_at_the_commit
*> rules: [GR-14.9.7.4-4, GR-14.7.9.3-4, GR-14.7.9.3-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-31, A.3-32, A.3-34, A.4.3, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.7.4 GR4: "For files specified in active APPLY COMMIT clauses that have been closed and not reopened
*> prior to the COMMIT statement, the file locks are released". F (sequential) and R (relative), both SHARING WITH NO
*> OTHER under APPLY COMMIT, are written and closed. Until the COMMIT each keeps its file lock. G and S name the same
*> physical files and no APPLY COMMIT clause: their OPEN is 61, without a RETRY phrase and with RETRY 2 TIMES
*> (§2023:14.7.9.3 GR4, §2023:9.1.13.9 GR1), and their DELETE FILE is 62 (§2023:9.1.13.9 GR2). After the COMMIT the
*> OPEN is 00, with RETRY FOREVER too, since no lock is left to wait for. No RETRY FOREVER is written while the lock
*> stands: the run unit would wait for itself. Fails if the CLOSE releases the lock, if the COMMIT does not, or if a
*> retry that fails gives another status.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCKCOMM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "lockcomf.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH NO OTHER FILE STATUS IS ST.
    SELECT G ASSIGN TO "lockcomf.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER FILE STATUS IS ST.
    SELECT R ASSIGN TO "lockcomr.dat" ORGANIZATION IS RELATIVE
        SHARING WITH NO OTHER FILE STATUS IS ST.
    SELECT S ASSIGN TO "lockcomr.dat" ORGANIZATION IS RELATIVE
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER FILE STATUS IS ST.
I-O-CONTROL.
    APPLY COMMIT ON F R.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(2).
FD G.
01 G-REC PIC X(2).
FD R.
01 R-REC PIC X(2).
FD S.
01 S-REC PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    WRITE F-REC FROM "F1"
    CLOSE F
    OPEN OUTPUT R
    WRITE R-REC FROM "R1"
    CLOSE R
    COMMIT
    OPEN EXTEND F
    WRITE F-REC FROM "F2"
    CLOSE F
    DISPLAY "F CLOSED " ST
    OPEN EXTEND G
    DISPLAY "G OPEN " ST
    OPEN EXTEND RETRY 2 TIMES G
    DISPLAY "G OPEN RETRY 2 TIMES " ST
    DELETE FILE G
    DISPLAY "G DELETE FILE " ST
    OPEN EXTEND R
    WRITE R-REC FROM "R2"
    CLOSE R
    DISPLAY "R CLOSED " ST
    OPEN I-O S
    DISPLAY "S OPEN " ST
    OPEN I-O RETRY 2 TIMES S
    DISPLAY "S OPEN RETRY 2 TIMES " ST
    DELETE FILE S
    DISPLAY "S DELETE FILE " ST
    COMMIT
    OPEN EXTEND G
    DISPLAY "G OPEN AFTER COMMIT " ST
    CLOSE G
    OPEN I-O RETRY FOREVER S
    DISPLAY "S OPEN AFTER COMMIT " ST
    CLOSE S
    STOP RUN.
