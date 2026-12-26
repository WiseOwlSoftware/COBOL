*>--- conformance-case
*> id: item8_not_for_a_nonfatal_condition
*> rules: [GR-14.6.13.1.3-8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:14.6.13.1.3 8): "However, if there is a fatal exception condition for a file subject to an active APPLY COMMIT
*> clause, then a ROLLBACK statement is executed unconditionally." The condition here is not fatal: F, which is subject to
*> the clause, is read at its end without the AT END phrase (I-O status 10, EC-I-O-AT-END, "NF" in Table 13), and checking
*> is not enabled. The USE procedure of F runs (§2023:14.9.30.4 GR24 d)) and no ROLLBACK is executed: WS-COUNT keeps the 2
*> it has after the COMMIT, and the file status item the 10.
*> pb3542_item8_before_resume_at_procedure is the program where the condition is fatal.
*> Fails (COUNT=   1 FS=00) if every unsuccessful statement on a file under the clause executes the ROLLBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. IT8NF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "it8nf.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
I-O-CONTROL.
    APPLY COMMIT ON F WS-COUNT.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 WS-COUNT PIC 9(4) VALUE 0.
01 WS-COUNT-E PIC ZZZ9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION PROCEDURE ON F.
H-P.
    DISPLAY "HANDLED FS=" FS.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "AAAA" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN INPUT F
    READ F
    DISPLAY "READ " F-REC
    ADD 1 TO WS-COUNT
    COMMIT
    ADD 1 TO WS-COUNT
    READ F
    MOVE WS-COUNT TO WS-COUNT-E
    DISPLAY "COUNT=" WS-COUNT-E " FS=" FS
    CLOSE F
    STOP RUN.
