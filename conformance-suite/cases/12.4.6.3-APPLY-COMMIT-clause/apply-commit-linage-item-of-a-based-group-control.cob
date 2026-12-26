*>--- conformance-case
*> id: apply-commit-linage-item-of-a-based-group-control
*> rules: [SR-12.4.6.3.3-10]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> The control of apply-commit-linage-item-of-a-based-group: the group has no BASED clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12ACGK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12ACGK.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS LN LINES.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 G.
    05 LN PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
