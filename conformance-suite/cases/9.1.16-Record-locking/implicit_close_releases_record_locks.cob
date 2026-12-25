*>--- conformance-case
*> id: implicit_close_releases_record_locks
*> rules: [GR-9.1.16-p5]
*> accept: {from: 2023}
*> requires: [A.4.7]
*> source-format: free
*>---
*> §2023:9.1.16: "Except for files subject to commit and rollback, all record locks established for a file are
*> released by the execution of an explicit or implicit CLOSE statement for the file." The implicit CLOSE here is the
*> one of CANCEL (§2023:14.9.5.4 GR9).
*> LKCANB reads record 1 WITH LOCK and returns with its file open. The file connector of LKCANA then meets the lock:
*> I-O status 51 (§2023:9.1.13.8). After CANCEL "LKCANB" the same READ is successful. A compiler whose CANCEL closes
*> the file and keeps its locks prints 51 again; one that releases the lock at the return of LKCANB prints 00 for the
*> first READ.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKCANA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT W ASSIGN TO "LKCAN.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL.
    SELECT A ASSIGN TO "LKCAN.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS AK
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS SA.
DATA DIVISION.
FILE SECTION.
FD W.
01 WR PIC X(4).
FD A.
01 AR PIC X(4).
WORKING-STORAGE SECTION.
01 AK PIC 9(4) VALUE 1.
01 SA PIC XX.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT W
    MOVE "ONE1" TO WR
    WRITE WR
    CLOSE W
    CALL "LKCANB"
    OPEN INPUT A
    READ A
    DISPLAY "HELD " SA
    CANCEL "LKCANB"
    READ A
    DISPLAY "AFTER CANCEL " SA " " AR
    CLOSE A
    STOP RUN.
END PROGRAM LKCANA.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKCANB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT B ASSIGN TO "LKCAN.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS BK
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD B.
01 BR PIC X(4).
WORKING-STORAGE SECTION.
01 BK PIC 9(4) VALUE 1.
01 SB PIC XX.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN INPUT B
    READ B WITH LOCK
    DISPLAY "LOCKED " SB
    GOBACK.
END PROGRAM LKCANB.
