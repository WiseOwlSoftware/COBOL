*>--- conformance-case
*> id: rewrite-file-apply-commit-with-lock
*> rules: [SR-14.9.35.3-5]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: rewrite-file-apply-commit-with-lock-control
*> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7, A.4.13]
*> source-format: free
*>---
*> §2023:14.9.35.3 SR5: "If the rewrite file is subject to an APPLY COMMIT clause, neither the WITH LOCK phrase nor the WITH
*> NO LOCK phrase shall be specified." The REWRITE statement names the file itself, by the FILE phrase; §2023:14.9.35.4 GR2:
*> "The rewrite file connector is the file connector referenced by file-name-1 or the file-name associated with
*> record-name-1."
*> Fails if the rule is checked for the record-name-1 form only.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWFACLK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rwfaclk.dat" ORGANIZATION IS RELATIVE.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 W PIC X(3) VALUE "NEW".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    WRITE F-REC FROM "OLD"
    CLOSE F
    OPEN I-O F
    READ F
    REWRITE FILE F FROM W WITH LOCK *> <<
    CLOSE F
    OPEN INPUT F
    READ F
    DISPLAY F-REC
    CLOSE F
    STOP RUN.
