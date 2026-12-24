*>--- conformance-case
*> id: rollback_external_item_of_retired_clause
*> rules: [GR-14.9.36.4-4, GR-14.9.36.4-5, GR-14.9.36.4-6]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.36.4 GR4 and GR5, the exception both make: an external item named in the APPLY COMMIT clause of a canceled program,
*> and of an INITIAL program that has been exited, IS restored while "another defining entry subject to an active APPLY COMMIT
*> clause still exists" (the main program's). Both called programs name the item in a clause of their own, so an
*> implementation that drops the item with the retired clause leaves 7 and 9.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBEXT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE 1 TO X.
    COMMIT.
    CALL "RBSUB".
    CANCEL "RBSUB".
    MOVE 7 TO X.
    ROLLBACK.
    DISPLAY "CANCELED " X.
    CALL "RBINI".
    DISPLAY "SET " X.
    ROLLBACK.
    DISPLAY "EXITED " X.
    STOP RUN.
END PROGRAM RBEXT.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBSUB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE 2 TO X.
    COMMIT.
    GOBACK.
END PROGRAM RBSUB.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBINI IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 EXTERNAL.
PROCEDURE DIVISION.
M.
    MOVE 9 TO X.
    GOBACK.
END PROGRAM RBINI.
