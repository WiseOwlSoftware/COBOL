*>--- conformance-case
*> id: file-status-item-based-itself-control
*> rules: [SR-12.4.5.8.3-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of file-status-item-based-itself: the item has no BASED clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12FSBK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12FSBK.DAT" FILE STATUS IS FS-1.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(10).
WORKING-STORAGE SECTION.
01 FS-1 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
