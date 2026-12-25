*>--- conformance-case
*> id: apply-commit-linage-item-of-a-based-group
*> rules: [SR-12.4.6.3.3-10]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: apply-commit-linage-item-of-a-based-group-control
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR10: no data item referenced by the LINAGE clause of a file of the APPLY COMMIT clause "shall be subject
*> to a BASED clause". The group of LN has the clause, not LN itself.
*> Fails if only the entry of the item is looked at.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12ACG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12ACG.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON F. *> <<
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS LN LINES.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 G BASED.
    05 LN PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
