*>--- conformance-case
*> id: apply_commit_of_an_exited_program_stays_active
*> rules: [GR-9.1.18.2-p1, GR-12.4.6.3.4-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:9.1.18.2: the APPLY COMMIT clauses of the runtime elements "remain active unless the containing runtime element is
*> both canceled or restored to an initial state, and there has been a COMMIT or a ROLLBACK statement".
*> ACXSUB is not an initial program and is not canceled. It alone names W in the clause, sets ONE and returns. The COMMIT of
*> ACXMAIN saves ONE, and the ROLLBACK restores it, for the clause of ACXSUB is still active. The clause is active after the
*> ROLLBACK too, so the second ROLLBACK restores ONE again.
*> Fails if the COMMIT or the ROLLBACK drops the clause of every exited element: TWO or SIX.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACXMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(3) EXTERNAL.
PROCEDURE DIVISION.
M.
    CALL "ACXSUB".
    COMMIT.
    MOVE "TWO" TO W.
    ROLLBACK.
    DISPLAY "AFTER THE COMMIT " W.
    MOVE "SIX" TO W.
    ROLLBACK.
    DISPLAY "AFTER THE ROLLBACK " W.
    STOP RUN.
END PROGRAM ACXMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACXSUB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON W.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(3) EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE "ONE" TO W.
    GOBACK.
END PROGRAM ACXSUB.
