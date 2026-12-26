*>--- conformance-case
*> id: apply_commit_on_items_and_files
*> rules: [FMT-12.4.6.3.2, GR-12.4.6.3.4-1, GR-14.9.36.4-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.2: APPLY COMMIT ON [ [ file-name-1 ] [ identifier-1 ] ] ... - file-names and identifiers in any number and any
*> order. Here an identifier, two file-names and an identifier. After the COMMIT all four are changed, and the ROLLBACK
*> restores each to its state at the COMMIT (§2023:14.9.36.4 GR3); W3, which the clause does not name, keeps its change.
*> Fails if the clause is refused in this order, or if an operand after the first of its kind is ignored, or if ROLLBACK
*> restores an item that the clause does not name.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ACSEV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "S23ACS1.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT F2 ASSIGN TO "S23ACS2.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON W1 F1 F2 W2.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(3).
FD F2.
01 R2 PIC X(3).
WORKING-STORAGE SECTION.
01 W1 PIC X(3) VALUE "OLD".
01 W2 PIC X(3) VALUE "OLD".
01 W3 PIC X(3) VALUE "OLD".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1 F2
    MOVE "OLD" TO R1 R2
    WRITE R1
    WRITE R2
    CLOSE F1 F2
    COMMIT
    OPEN OUTPUT F1 F2
    MOVE "NEW" TO R1 R2 W1 W2 W3
    WRITE R1
    WRITE R2
    CLOSE F1 F2
    ROLLBACK
    OPEN INPUT F1 F2
    READ F1 AT END MOVE "END" TO R1 END-READ
    READ F2 AT END MOVE "END" TO R2 END-READ
    DISPLAY "W1 " W1 " F1 " R1 " F2 " R2 " W2 " W2 " W3 " W3
    CLOSE F1 F2
    STOP RUN.
