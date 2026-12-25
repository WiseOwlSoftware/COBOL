*>--- conformance-case
*> id: apply_commit_program_called_under_a_merge
*> rules: [GR-12.4.6.3.4-4]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
*> source-format: free
*>---
*> §2023:12.4.6.3.4 GR4: "If a runtime element that contains an APPLY COMMIT clause is attempted to be invoked under the control of
*> a file sort or a merge, then the EC-FLOW-APPLY exception condition is set to exist." Here the output procedure of a MERGE
*> calls S23ACMGS, which has the clause. The condition, EC-FLOW-APPLY-COMMIT in Table 13 (§2023:14.6.13.1.6) and fatal, is
*> checked; the declarative handles it and resumes at the statement after the CALL. S23ACMGS is not executed.
*> Fails if the condition is not set to exist under a MERGE, or if the called program runs.
>>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ACMGM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "S23ACMGS".
    SELECT F ASSIGN TO "S23ACMF.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT G ASSIGN TO "S23ACMG.DAT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
SD S.
01 S-REC.
   05 S-KEY PIC 9.
FD F.
01 F-REC PIC X.
FD G.
01 G-REC PIC X.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
D-P.
    DISPLAY "EC-FLOW-APPLY-COMMIT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F G
    MOVE "1" TO F-REC
    WRITE F-REC
    MOVE "2" TO G-REC
    WRITE G-REC
    CLOSE F G
    MERGE S ON ASCENDING KEY S-KEY USING F G OUTPUT PROCEDURE IS OUT-S
    DISPLAY "END"
    STOP RUN.
OUT-S SECTION.
OUT-P.
    CALL "S23ACMGS"
    DISPLAY "AFTER THE CALL".
END PROGRAM S23ACMGM.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ACMGS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON W.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X VALUE "I".
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "THE CALLED PROGRAM RUNS"
    GOBACK.
END PROGRAM S23ACMGS.
