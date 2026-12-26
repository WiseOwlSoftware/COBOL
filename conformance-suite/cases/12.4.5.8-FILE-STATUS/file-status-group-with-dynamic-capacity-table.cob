*>--- conformance-case
*> id: file-status-group-with-dynamic-capacity-table
*> rules: [SR-12.4.5.8.3-3, 2014-SR-12.4.4.7.2-3]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: file-status-group-with-dynamic-capacity-table-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:12.4.5.8.3 SR3 (§2014:12.4.4.7.2 SR3): "Data-name-1 shall not
*> reference a dynamic-length elementary item or a variable-length group."
*> A variable-length group has "at least one dynamic-length elementary item
*> or dynamic-capacity table as a subordinate item" (§2014:8.5.1.9): G has a
*> dynamic-capacity table and no dynamic-length item.
*> Accepted by a compiler that looks only for a dynamic-length item in G.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BFSD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "r3bfsd.dat"
        FILE STATUS IS G. *> <<
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X.
WORKING-STORAGE SECTION.
01 G.
    05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 2.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
