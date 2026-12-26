*>--- conformance-case
*> id: apply_commit_is_inactive_before_its_program_is_called
*> rules: [GR-9.1.18.2-p1, GR-12.4.6.3.4-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:9.1.18.2: the APPLY COMMIT clauses of the runtime elements "are activated as and when they are invoked", and
*> §2023:12.4.6.3.4 GR5: a clause "is active when the runtime element in which it is contained has been activated".
*> The clause of ACBSUB names the external item X; the main program has no clause. Before ACBSUB is called no clause is
*> active, so the COMMIT does not save X and the ROLLBACK does not restore it: TWO. After the call the clause is
*> active: the COMMIT saves TEN and the ROLLBACK restores it.
*> Fails if the clauses of all the programs are active from the start of the run unit: the first line then ends in ONE.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACBMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3) EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ONE" TO X
    COMMIT
    MOVE "TWO" TO X
    ROLLBACK
    DISPLAY "BEFORE THE CALL " X
    CALL "ACBSUB"
    MOVE "TEN" TO X
    COMMIT
    MOVE "SIX" TO X
    ROLLBACK
    DISPLAY "AFTER THE CALL " X
    STOP RUN.
END PROGRAM ACBMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACBSUB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3) EXTERNAL.
PROCEDURE DIVISION.
SUB-P.
    GOBACK.
END PROGRAM ACBSUB.
