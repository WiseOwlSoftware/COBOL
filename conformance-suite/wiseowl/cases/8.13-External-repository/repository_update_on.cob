*>--- conformance-case
*> id: repository_update_on
*> rules: [2014-GR-8.13-p3, 2002-GR-8.13-p4, GR-8.13-p3]
*> accept: {from: 2002}
*> files: [repository_update_on_lib.cbl]
*> build: ["repository_update_on_lib.cbl > REPOUPD", "{self}"]
*> source-format: free
*>---
*> §2014:8.13 p3: "The implementor shall provide a mechanism that allows the user to specify whether to update the external
*> repository when a compilation unit is compiled." WiseOwl's mechanism is the option --repository-update on|off
*> (docs/conformance, the item of Annex A.1 on the external repository), and on is the default. The library is compiled
*> with it, so its compilation puts the signature of REPOUPD in the repository, and this program, which takes the description
*> of REPOUPD from there, compiles and calls it. repository_update_off is the same pair with off: it is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. REPOON.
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
END PROGRAM REPOON.
