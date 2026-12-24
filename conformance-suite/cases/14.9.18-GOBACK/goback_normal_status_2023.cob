*>--- conformance-case
*> id: goback_normal_status_2023
*> rules: [GR-14.9.18.4-8]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.18.4 GR8: "If the GOBACK statement is executing in a main program and the NORMAL phrase is specified, the
*> operating system will indicate a normal termination of the run unit if such a capability exists within the operating system."
*> The run unit ends at the statement, as a run the suite judges by its lines and by a normal end.
*> Fails if the phrase is refused, if the program goes on after the statement, or if the run ends as in error.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBNORM23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC X VALUE "Y".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "BEFORE"
    IF F = "Y"
        GOBACK WITH NORMAL STATUS
    END-IF
    DISPLAY "GOES ON"
    STOP RUN.
