*>--- conformance-case
*> id: merge-nested-in-exception-perform
*> rules: [SR-14.9.24.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: merge-nested-in-exception-perform-control
*> source-format: free
*>---
*> §2023:14.9.24.3 SR1: "A MERGE statement may appear anywhere in the procedure division except in imperative-statement-1 of
*> an exception-checking PERFORM statement". The MERGE statement of the marked line stands in an IF statement of
*> imperative-statement-1. Fails if only the statements directly in imperative-statement-1 are checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. MRGNEST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SW ASSIGN TO "mrgnestw.dat".
    SELECT F1 ASSIGN TO "mrgnest1.dat".
    SELECT F2 ASSIGN TO "mrgnest2.dat".
    SELECT F3 ASSIGN TO "mrgnest3.dat".
DATA DIVISION.
FILE SECTION.
SD SW.
01 SR.
   05 SK PIC X(4).
FD F1.
01 R1 PIC X(4).
FD F2.
01 R2 PIC X(4).
FD F3.
01 R3 PIC X(4).
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
        IF N = 0
            MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3 *> <<
        END-IF
    WHEN EC-I-O
        DISPLAY "A"
    END-PERFORM
    STOP RUN.
