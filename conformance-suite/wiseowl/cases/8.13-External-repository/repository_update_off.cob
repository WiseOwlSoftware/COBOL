*>--- conformance-case
*> id: repository_update_off
*> rules: [2014-GR-8.13-p3, 2002-GR-8.13-p4, GR-8.13-p3]
*> files: [repository_update_off_lib.cbl]
*> build: ["repository_update_off_lib.cbl > REPOUPD", "{self}"]
*> source-format: free
*>---
*> §2014:8.13 p3: "The implementor shall provide a mechanism that allows the user to specify whether to update the external
*> repository when a compilation unit is compiled." WiseOwl's mechanism is the option --repository-update on|off
*> (docs/conformance, the item of Annex A.1 on the external repository). The library is compiled with off
*> (wiseowl/options/repository_update_off.repository_update_off_lib.cbl.json), so its compilation puts no signature of
*> REPOUPD in the repository, and this program, which takes the description of REPOUPD from there, is refused: COBOL5968.
*> repository_update_on is the same pair with the default, on: it compiles and runs.
IDENTIFICATION DIVISION.
PROGRAM-ID. REPOOFF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM REPOUPD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
M1.
    CALL REPOUPD USING A
    STOP RUN.
END PROGRAM REPOOFF.
