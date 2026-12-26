*>--- conformance-case
*> id: commit_keeps_the_lock_of_a_file_opened_again
*> rules: [GR-14.9.7.4-4, GR-9.1.15-p8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.7.4 GR4: "For files specified in active APPLY COMMIT clauses that have been closed and not reopened prior to the
*> COMMIT statement, the file locks are released."
*> A, in the APPLY COMMIT clause, and B are two file connectors of one physical file, and B shares with no other. A is opened,
*> closed and opened again before the first COMMIT: it is still open, so the OPEN of B is refused with status 61. A is closed
*> before the second COMMIT, so its lock is released and B opens.
*> Fails if COMMIT releases the file locks of every file of the clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. COMREOP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "comreop.dat"
        ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER
        FILE STATUS IS SA.
    SELECT B ASSIGN TO "comreop.dat"
        ORGANIZATION IS SEQUENTIAL
        SHARING WITH NO OTHER
        FILE STATUS IS SB.
I-O-CONTROL.
    APPLY COMMIT ON A.
DATA DIVISION.
FILE SECTION.
FD A.
01 AR PIC X(2).
FD B.
01 BR PIC X(2).
WORKING-STORAGE SECTION.
01 SA PIC XX.
01 SB PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT A
    WRITE AR FROM "C1"
    CLOSE A
    OPEN INPUT A
    COMMIT
    OPEN INPUT B
    DISPLAY "OPENED AGAIN " SB
    CLOSE A
    COMMIT
    OPEN INPUT B
    DISPLAY "CLOSED " SB
    CLOSE B
    STOP RUN.
