*>--- conformance-case
*> id: rc17-close-multi-nested-in-f3-ok
*> rules: [SR-14.9.6.3-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of rc17-close-multi-nested-in-f3: two CLOSE
*> statements, each with one file-name.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17J-C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "rc17j1.dat" ORGANIZATION SEQUENTIAL.
    SELECT F2 ASSIGN TO "rc17j2.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(4).
FD F2.
01 R2 PIC X(4).
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
    OPEN OUTPUT F1 F2
    PERFORM
        IF N = 1
            CLOSE F1 CLOSE F2
        END-IF
    WHEN EC-I-O
        DISPLAY "A"
    END-PERFORM
    DISPLAY "DONE"
    STOP RUN.
