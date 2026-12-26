*>--- conformance-case
*> id: open-two-files-nested-in-exception-perform
*> rules: [SR-14.9.27.3-3]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: open-two-files-nested-in-exception-perform-control
*> source-format: free
*>---
*> §2023:14.9.27.3 SR3: "An OPEN statement that specifies file-name-1 more than once shall not be specified in
*> imperative-statement-1 of an exception-checking PERFORM statement." The marked OPEN statement, with two file-names,
*> stands in an IF statement of imperative-statement-1. Fails if only the statements directly in imperative-statement-1
*> are checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPNNEST.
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
            OPEN OUTPUT F1 F2 *> <<
        END-IF
    WHEN EC-I-O
        DISPLAY "A"
    END-PERFORM
    CLOSE F1 F2
    DISPLAY "DONE"
    STOP RUN.
