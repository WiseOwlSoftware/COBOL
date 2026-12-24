*>--- conformance-case
*> id: goback_error_status_2023
*> rules: [GR-14.9.18.4-7]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.18.4 GR7: "If the GOBACK is executing in a main program and the ERROR phrase is specified, the operating system
*> will indicate an error termination of the run unit if such a capability exists within the operating system."
*> The run unit ends at the statement; what the operating system indicates, and whether it can, is outside the program.
*> Fails if the phrase is refused or if the program goes on after the statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBERR23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC X VALUE "Y".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "BEFORE"
    IF F = "Y"
        GOBACK WITH ERROR STATUS
    END-IF
    DISPLAY "GOES ON"
    STOP RUN.
