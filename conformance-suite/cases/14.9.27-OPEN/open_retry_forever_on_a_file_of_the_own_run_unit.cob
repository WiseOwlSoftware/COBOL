*>--- conformance-case
*> id: open_retry_forever_on_a_file_of_the_own_run_unit
*> rules: [GR-14.9.27.4-24, DOC-A.1-109, 2014-GR-14.9.26.3-23, 2002-GR-14.8.26.3-23]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: RETRY FOREVER attempts "until the input-output operation has been completed" (§2023:14.7.9.3 GR3),
*> and the holder of the file is a connector of the run unit that waits, so a conforming implementation may wait for
*> ever. WiseOwl does not wait for its own run unit (docs/CONFORMANCE.md DOC-A.1-109): the OPEN ends with 61, the
*> status of a file sharing conflict (§2023:9.1.13.9 GR1), and not with 52. After the CLOSE of A the same OPEN is
*> successful.
IDENTIFICATION DIVISION.
PROGRAM-ID. RFVOPEN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "rfvopen.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
    SELECT B ASSIGN TO "rfvopen.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD A.
01 A-REC PIC X(5).
FD B.
01 B-REC PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT A
    MOVE "HELLO" TO A-REC
    WRITE A-REC
    DISPLAY "HELD " ST
    OPEN INPUT SHARING WITH NO OTHER RETRY FOREVER B
    DISPLAY "OPEN " ST
    CLOSE A
    OPEN INPUT SHARING WITH NO OTHER RETRY FOREVER B
    DISPLAY "OPEN AFTER THE CLOSE " ST
    CLOSE B
    STOP RUN.
