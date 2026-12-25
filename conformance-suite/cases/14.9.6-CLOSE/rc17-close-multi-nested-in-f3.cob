*>--- conformance-case
*> id: rc17-close-multi-nested-in-f3
*> rules: [SR-14.9.6.3-3]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: rc17-close-multi-nested-in-f3-ok
*> source-format: free
*>---
*> §2023:14.9.6.3 SR3: "A CLOSE statement that specifies more
*> than one file-name shall not be specified in
*> imperative-statement-1 in an exception-checking PERFORM
*> statement." The statement of the marked line stands in an IF
*> statement of imperative-statement-1. Fails if only the
*> statements directly in imperative-statement-1 are checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17J.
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
            CLOSE F1 F2 *> <<
        END-IF
    WHEN EC-I-O
        DISPLAY "A"
    END-PERFORM
    DISPLAY "DONE"
    STOP RUN.
