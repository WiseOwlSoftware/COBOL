*>--- conformance-case
*> id: apply_commit_of_a_canceled_program
*> rules: [GR-12.4.6.3.4-5, GR-9.1.18.2-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-34, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.4 GR5: "An APPLY COMMIT clause is active when the runtime element in which it is contained has been activated and,
*> in the case of canceled runtime elements and exited initial programs, has not been deactivated by a COMMIT or ROLLBACK
*> statement." S23ACCNS writes record 1, executes COMMIT and writes record 2; then it is canceled. Its clause is still active,
*> so the ROLLBACK of S23ACCNM takes record 2 away and leaves record 1, the state at the last COMMIT.
*> S23ACCNS is then called again, writes record 2 again and is canceled, and COMMIT makes it permanent and deactivates the
*> clause: the ROLLBACK after it takes nothing away.
*> Fails if CANCEL ends the clause: record 2 is there the first time.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ACCNM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 HOW PIC X VALUE "1".
PROCEDURE DIVISION.
MAIN-P.
    CALL "S23ACCNS" USING HOW
    CANCEL "S23ACCNS"
    ROLLBACK
    DISPLAY "AFTER ROLLBACK"
    CALL "S23ACCNR"
    MOVE "2" TO HOW
    CALL "S23ACCNS" USING HOW
    CANCEL "S23ACCNS"
    COMMIT
    ROLLBACK
    DISPLAY "AFTER COMMIT AND ROLLBACK"
    CALL "S23ACCNR"
    STOP RUN.
END PROGRAM S23ACCNM.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ACCNS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23ACCN.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL.
01 R PIC X(8).
LINKAGE SECTION.
01 HOW PIC X.
PROCEDURE DIVISION USING HOW.
SUB-P.
    IF HOW = "1"
        OPEN OUTPUT F
        MOVE "RECORD 1" TO R
        WRITE R
        CLOSE F
        COMMIT
    END-IF
    OPEN EXTEND F
    MOVE "RECORD 2" TO R
    WRITE R
    CLOSE F
    GOBACK.
END PROGRAM S23ACCNS.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ACCNR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT G ASSIGN TO "S23ACCN.DAT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD G.
01 G-REC PIC X(8).
PROCEDURE DIVISION.
SUB-P.
    OPEN INPUT G
    PERFORM 3 TIMES
        READ G
            AT END EXIT PERFORM
            NOT AT END DISPLAY "  " G-REC
        END-READ
    END-PERFORM
    CLOSE G
    GOBACK.
END PROGRAM S23ACCNR.
