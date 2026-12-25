*>--- conformance-case
*> id: write_open_mode_48
*> rules: [GR-9.1.13.7-8, GR-14.9.51.4-3, 2014-GR-9.1.12.6-8, 2014-GR-14.9.47.3-1, 2002-GR-9.1.12.6-8,
*>    2002-GR-14.8.47.3-1, GR-14.9.27.4-6, GR-14.9.51.4-1]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-34, A.4.12]
*> source-format: free
*>---
*> §2014:14.9.47.3 GR1: "If the access mode of the write file is sequential, the open mode of the write file connector shall
*> be extend or output. Otherwise, the open mode of the write file connector shall be I-O or output. If the open mode is not
*> as described, the execution of the WRITE statement is unsuccessful and the I-O status for the write file connector is set
*> to '48'."
*> S has sequential access: not open 48, output 00, input 48, I-O 48, extend 00. F has random access: not open 48, output
*> 00, input 48, I-O 00. The last READs show that S holds the two records of the successful WRITEs alone and that record 2 of
*> F is the I-O mode's. The action after a fatal status is the implementor's (§2014:9.1.12), so the USE procedures leave by
*> RESUME.
IDENTIFICATION DIVISION.
PROGRAM-ID. MODE48.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "mode48s.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
    SELECT F ASSIGN TO "mode48r.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD S.
01 T PIC X(4).
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(2) VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON S F.
D1-P.
    DISPLAY "USE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    DISPLAY "SEQUENTIAL NOT OPEN"
    MOVE "S-NO" TO T
    WRITE T
    OPEN OUTPUT S
    MOVE "S-OU" TO T
    WRITE T
    DISPLAY "SEQUENTIAL OUTPUT " FS
    CLOSE S
    OPEN INPUT S
    DISPLAY "SEQUENTIAL INPUT"
    MOVE "S-IN" TO T
    WRITE T
    CLOSE S
    OPEN I-O S
    DISPLAY "SEQUENTIAL I-O"
    MOVE "S-IO" TO T
    WRITE T
    CLOSE S
    OPEN EXTEND S
    MOVE "S-EX" TO T
    WRITE T
    DISPLAY "SEQUENTIAL EXTEND " FS
    CLOSE S
    DISPLAY "RANDOM NOT OPEN"
    MOVE "F-NO" TO R
    WRITE R
    OPEN OUTPUT F
    MOVE "F-OU" TO R
    WRITE R
    DISPLAY "RANDOM OUTPUT " FS
    CLOSE F
    OPEN INPUT F
    DISPLAY "RANDOM INPUT"
    MOVE 2 TO RK
    MOVE "F-IN" TO R
    WRITE R
    CLOSE F
    OPEN I-O F
    MOVE "F-IO" TO R
    WRITE R
    DISPLAY "RANDOM I-O " FS
    READ F
    DISPLAY "READ " FS " " R
    CLOSE F
    OPEN INPUT S
    PERFORM 3 TIMES
        READ S
            AT END DISPLAY "READ " FS
            NOT AT END DISPLAY "READ " FS " " T
        END-READ
    END-PERFORM
    CLOSE S
    STOP RUN.
