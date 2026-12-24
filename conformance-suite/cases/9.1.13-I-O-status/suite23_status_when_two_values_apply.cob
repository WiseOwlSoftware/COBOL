*>--- conformance-case
*> id: suite23_status_when_two_values_apply
*> rules: [GR-9.1.13.1-p7]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.13.1: "9.1.13.2 through 9.1.13.11 specify the values placed in the I-O status for the previously
*> named conditions resulting from the execution of an input-output operation. If more than one value applies,
*> the implementor determines which of the applicable values to place in the I-O status."
*> An indexed file is written in the sequential access mode. The record "1 A" after "2 A" has a lower prime key
*> (21, §2023:9.1.13.5 item 1) and the alternate key of a record that is there, with no DUPLICATES phrase (22,
*> item 2): one of the two values shall be set, and which one is the implementor's, so the program accepts both.
*> With only one of the errors the value is that error's.
*> Fails if a value is set that does not apply to the statement (OTHER), 00 among them.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23TWOV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23TWOV.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS F-KEY ALTERNATE RECORD KEY IS F-ALT FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC.
    05 F-KEY PIC X.
    05 F-ALT PIC X.
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "2A" TO F-REC
    WRITE F-REC INVALID KEY CONTINUE END-WRITE
    DISPLAY "NONE     " ST
    MOVE "1B" TO F-REC
    WRITE F-REC INVALID KEY CONTINUE END-WRITE
    DISPLAY "SEQUENCE " ST
    MOVE "3A" TO F-REC
    WRITE F-REC INVALID KEY CONTINUE END-WRITE
    DISPLAY "DOUBLE   " ST
    MOVE "1A" TO F-REC
    WRITE F-REC INVALID KEY CONTINUE END-WRITE
    IF ST = "21" OR ST = "22"
        DISPLAY "BOTH     21 OR 22"
    ELSE
        DISPLAY "BOTH     OTHER " ST
    END-IF
    CLOSE F
    STOP RUN.
