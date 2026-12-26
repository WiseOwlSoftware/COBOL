*>--- conformance-case
*> id: lock-mode-multiple-line-sequential
*> rules: [SR-12.4.5.9.3-2]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: lock-mode-multiple-line-sequential-control
*> requires: [A.4.7]
*> source-format: free
*>---
*> §2023:12.4.5.9.3 SR2: "The MULTIPLE phrase shall not be specified for a file described with sequential organization or
*> sequential access mode." Line sequential is the second of the two sequential organizations.
*> Fails if the rule is applied to record sequential files alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12LML.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12LML.DAT" ORGANIZATION IS LINE SEQUENTIAL *> <<
        LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
