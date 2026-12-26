*>--- conformance-case
*> id: external_linage_items_with_the_external_clause
*> rules: [GR-14.8.4.2-p1]
*> accept: {from: 2023}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.8.4.2: "For each external file connector, the file status, linage and relative key data items shall be external
*> data items". The LINAGE clause of the external file names four data items.
*> Each has the EXTERNAL clause: the program is compiled and runs. The control of external-linage-bottom-item-not-external.
IDENTIFICATION DIVISION.
PROGRAM-ID. XLNALL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "xlnall.dat".
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL
    LINAGE IS L1 LINES
    WITH FOOTING AT L2
    LINES AT TOP L3
    LINES AT BOTTOM L4
    .
01 F-REC PIC X(10).
WORKING-STORAGE SECTION.
01 L1 PIC 99 EXTERNAL.
01 L2 PIC 99 EXTERNAL.
01 L3 PIC 99 EXTERNAL.
01 L4 PIC 99 EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUNS"
    STOP RUN.
