*>--- conformance-case
*> id: rollback_external_item_of_an_initial_program_not_exited
*> rules: [GR-14.9.36.4-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:14.9.36.4 GR5: data items in initial programs that have been
*> exited are not restored, "unless they are external items for which
*> another defining entry subject to an active APPLY COMMIT clause still
*> exists in a runtime element for which the initial attribute has not been
*> specified or that runtime element has not yet been exited".
*> RBINB and RBINC are both initial and both name the external item X in an
*> APPLY COMMIT clause; the main program has no such clause. RBINC changes
*> X and is exited. RBINB is still executing when it executes ROLLBACK, so X
*> takes the value of the last COMMIT, ONE1. A compiler that counts the
*> clauses of programs without the initial attribute only leaves NINE.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBINA.
PROCEDURE DIVISION.
M.
    CALL "RBINB"
    STOP RUN.
END PROGRAM RBINA.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBINB IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE "ONE1" TO X
    COMMIT
    CALL "RBINC"
    DISPLAY "BEFORE " X
    ROLLBACK
    DISPLAY "AFTER  " X
    GOBACK.
END PROGRAM RBINB.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBINC IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE "NINE" TO X
    GOBACK.
END PROGRAM RBINC.
