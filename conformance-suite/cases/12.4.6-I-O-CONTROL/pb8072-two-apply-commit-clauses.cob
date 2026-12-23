*>--- conformance-case
*> id: pb8072-two-apply-commit-clauses
*> rules: [FMT-12.4.6.2]
*> source-format: free
*>---
*> §2023:12.4.6.2 prints the APPLY COMMIT clause once and the SAME clause with an ellipsis, so the paragraph has at most one APPLY
*> COMMIT clause (§2023:5.2.7: only an ellipsis lets a portion of a format be repeated). "Another APPLY COMMIT clause" of §2023:12.4.6.3.3
*> SR8 is the clause of another source element. Refused; a compiler that merges the two clauses fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC10.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "s9".
I-O-CONTROL.
    APPLY COMMIT ON F.
    APPLY COMMIT ON X.
DATA DIVISION.
FILE SECTION.
FD F. 01 R PIC X(5).
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
    DISPLAY "OK" STOP RUN.
