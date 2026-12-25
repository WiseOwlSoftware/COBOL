*>--- conformance-case
*> id: apply-commit-in-a-function
*> rules: [SR-12.4.6.3.3-5]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: apply-commit-in-a-function-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR5: "This clause shall not be specified in a recursive source element." "Functions and methods
*> are always recursive." (§2023:8.6.6), so the clause may not stand in a function.
*> Fails if only the RECURSIVE clause of a program is looked for.
IDENTIFICATION DIVISION.
FUNCTION-ID. P31ACF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON WS-A. *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-A PIC X(4) VALUE "ABCD".
LINKAGE SECTION.
01 R PIC X(4).
PROCEDURE DIVISION RETURNING R.
MAIN-P.
    MOVE WS-A TO R
    GOBACK.
END FUNCTION P31ACF.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31ACM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION P31ACF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION P31ACF TO X
    DISPLAY X
    STOP RUN.
END PROGRAM P31ACM.
