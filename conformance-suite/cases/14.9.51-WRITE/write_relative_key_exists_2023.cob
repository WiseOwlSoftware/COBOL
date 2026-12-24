*>--- conformance-case
*> id: write_relative_key_exists_2023
*> rules: [GR-14.9.51.4-33]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.51.4 GR33: "The invalid key condition exists under the following circumstances": a) "When the value of the
*> relative key data item specifies a record that already exists in the file, the I-O status associated with the write file
*> connector is set to '22'." c) "When the number of significant digits in the relative record number is larger than the size
*> of the relative key data item specified for the file, the I-O status associated with the write file connector is set to '24'."
*> R1 writes record 2 twice; the second time is a). S writes in sequential access with a relative key of one digit; the tenth
*> record number has two, which is c). The boundary of b) is defined outside the program, so it is not here.
*> Fails if the second record 2 or the tenth record of S is written or has another status, or if record 2 is changed.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRRELKEY23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT R1 ASSIGN TO "wrrelk1.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K1 FILE STATUS IS ST.
    SELECT S ASSIGN TO "wrrelk2.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS K2 FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD R1.
01 R1-REC PIC X(3).
FD S.
01 S-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 K1 PIC 99.
01 K2 PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT R1
    MOVE 2 TO K1 MOVE "abc" TO R1-REC
    PERFORM WRITE-R1
    MOVE "xyz" TO R1-REC
    PERFORM WRITE-R1
    MOVE 3 TO K1
    PERFORM WRITE-R1
    CLOSE R1
    OPEN INPUT R1
    MOVE 2 TO K1
    READ R1
    DISPLAY "RECORD 2 " R1-REC
    CLOSE R1
    OPEN OUTPUT S
    PERFORM 8 TIMES
        MOVE "seq" TO S-REC
        WRITE S-REC INVALID KEY DISPLAY "EARLY " ST END-WRITE
    END-PERFORM
    PERFORM 2 TIMES
        MOVE "seq" TO S-REC
        WRITE S-REC
            INVALID KEY DISPLAY "INVALID " ST
            NOT INVALID KEY DISPLAY "WRITTEN " ST
        END-WRITE
    END-PERFORM
    CLOSE S
    STOP RUN.
WRITE-R1.
    WRITE R1-REC
        INVALID KEY DISPLAY "INVALID " ST
        NOT INVALID KEY DISPLAY "WRITTEN " ST
    END-WRITE.
