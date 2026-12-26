*>--- conformance-case
*> id: open-two-files-nested-in-exception-perform-control
*> rules: [SR-14.9.27.3-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of open-two-files-nested-in-exception-perform: two OPEN statements, each with one file-name.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPNNESTC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "opnnest1.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT F2 ASSIGN TO "opnnest2.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(4).
FD F2.
01 R2 PIC X(4).
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        IF N = 0
            OPEN OUTPUT F1 OPEN OUTPUT F2
        END-IF
    WHEN EC-I-O
        DISPLAY "A"
    END-PERFORM
    CLOSE F1 F2
    DISPLAY "DONE"
    STOP RUN.
