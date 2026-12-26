*>--- conformance-case
*> id: apply_commit_clause_before_the_first_activation
*> rules: [GR-12.4.6.3.4-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.4 GR5: "An APPLY COMMIT clause is active when the runtime element in which it is contained has been
*> activated".
*> W is external. ACLATEM has no APPLY COMMIT clause; the clause of ACLATES names W. Before ACLATES is called the first time
*> no clause is active, so COMMIT saves nothing and ROLLBACK restores nothing (§2023:14.9.7.4 GR1, §2023:14.9.36.4 GR1): W keeps
*> TWO. After the call the clause is active: COMMIT saves TWO, and ROLLBACK restores it in place of SIX.
*> A compiler that takes every clause of the run unit as active from the start displays ONE on the first line.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACLATEM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(3) EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ONE" TO W
    COMMIT
    MOVE "TWO" TO W
    ROLLBACK
    DISPLAY "BEFORE THE CALL " W
    CALL "ACLATES"
    COMMIT
    MOVE "SIX" TO W
    ROLLBACK
    DISPLAY "AFTER THE CALL " W
    STOP RUN.
END PROGRAM ACLATEM.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACLATES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON W.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(3) EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM ACLATES.
