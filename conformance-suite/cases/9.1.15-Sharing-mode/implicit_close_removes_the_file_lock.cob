*>--- conformance-case
*> id: implicit_close_removes_the_file_lock
*> rules: [GR-9.1.15-p8]
*> accept: {from: 2023}
*> requires: [A.4.7]
*> source-format: free
*>---
*> §2023:9.1.15: "The file lock is removed by an explicit or implicit CLOSE statement executed for that file connector".
*> The called program opens the file SHARING WITH NO OTHER and returns without a CLOSE, so its file connector stays open
*> and its lock refuses the OPEN of the calling program: 61. By §2023:14.9.5.4 GR9, "an
*> implicit CLOSE statement without any optional phrases is executed for each file-name associated with an internal file
*> connector that is open in the program referenced in the CANCEL statement": the same OPEN is then 00, and the record
*> is there.
*> Fails if the CANCEL leaves the lock, or if the lock ends when the called program returns.
IDENTIFICATION DIVISION.
PROGRAM-ID. IMPCLOSE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "impclose.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    CALL "IMPCLOS2"
    OPEN INPUT F
    DISPLAY "AFTER THE CALL " ST
    CANCEL "IMPCLOS2"
    OPEN INPUT F
    DISPLAY "AFTER THE CANCEL " ST
    READ F AT END DISPLAY "NO RECORD" END-READ
    DISPLAY F-REC
    CLOSE F
    STOP RUN.
END PROGRAM IMPCLOSE.
IDENTIFICATION DIVISION.
PROGRAM-ID. IMPCLOS2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT G ASSIGN TO "impclose.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH NO OTHER FILE STATUS IS G-ST.
DATA DIVISION.
FILE SECTION.
FD G.
01 G-REC PIC X(4).
WORKING-STORAGE SECTION.
01 G-ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT G
    MOVE "LOCK" TO G-REC
    WRITE G-REC
    DISPLAY "HELD " G-ST
    GOBACK.
END PROGRAM IMPCLOS2.
