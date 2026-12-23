*>--- conformance-case
*> id: rc17-close-multi-nested-in-f3
*> rules: [SR-14.9.6.3-3]
*> source-format: free
*>---
*> Refused: the CLOSE of two files stands in an IF statement within
*> imperative-statement-1 of an exception-checking PERFORM (§2023:14.9.6.3 SR3).
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17J.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "rc17j1.dat" ORGANIZATION LINE SEQUENTIAL.
    SELECT F2 ASSIGN TO "rc17j2.dat" ORGANIZATION LINE SEQUENTIAL.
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
            CLOSE F1 F2
        END-IF
    WHEN EC-I-O
        DISPLAY "A"
    END-PERFORM
    STOP RUN.
END PROGRAM RC17J.
