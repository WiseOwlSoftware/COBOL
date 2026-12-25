*>--- conformance-case
*> id: delete_file_retry_forever_on_a_file_of_the_own_run_unit
*> rules: [GR-14.9.10.4-15, DOC-A.1-109]
*> accept: {from: 2023}
*> requires: [A.3-31, A.3-46, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: RETRY FOREVER attempts "until the input-output operation has been completed" (§2023:14.7.9.3 GR3),
*> and the holder of the file is a connector of the run unit that waits, so a conforming implementation may wait for
*> ever. WiseOwl does not wait for its own run unit (docs/CONFORMANCE.md DOC-A.1-109): the DELETE FILE ends with 62,
*> the status of a file sharing conflict (§2023:9.1.13.9 GR2), so the exception condition is EC-I-O-FILE-SHARING and
*> not EC-I-O-RECORD-OPERATION. After the CLOSE of A the same statement is successful.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RFVDELF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "rfvdelf.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS A-ST.
    SELECT B ASSIGN TO "rfvdelf.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS B-ST.
DATA DIVISION.
FILE SECTION.
FD A.
01 A-REC PIC X(5).
FD B.
01 B-REC PIC X(5).
WORKING-STORAGE SECTION.
01 A-ST PIC XX.
01 B-ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT A
    MOVE "HELLO" TO A-REC
    WRITE A-REC
    DELETE FILE B RETRY FOREVER
        ON EXCEPTION DISPLAY "HELD " B-ST " " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
        NOT ON EXCEPTION DISPLAY "HELD, DELETED " B-ST
    END-DELETE
    CLOSE A
    DELETE FILE B RETRY FOREVER
        ON EXCEPTION DISPLAY "CLOSED, REFUSED " B-ST
        NOT ON EXCEPTION DISPLAY "CLOSED " B-ST
    END-DELETE
    STOP RUN.
