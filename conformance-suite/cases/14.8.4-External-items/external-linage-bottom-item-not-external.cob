*>--- conformance-case
*> id: external-linage-bottom-item-not-external
*> rules: [GR-14.8.4.2-p1]
*> flag: {kind: syntax, at: {from: 2023}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: external_linage_items_with_the_external_clause
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.8.4.2: "For each external file connector, the file status, linage and relative key data items shall be external
*> data items". The LINAGE clause of the external file names four data items.
*> The last of them, that of the LINES AT BOTTOM phrase, has no EXTERNAL clause.
*> Fails if a compiler looks at the first data item of the clause alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. XLNBOT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "xlnbot.dat".
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL
    LINAGE IS L1 LINES
    WITH FOOTING AT L2
    LINES AT TOP L3
    LINES AT BOTTOM L4 *> <<
    .
01 F-REC PIC X(10).
WORKING-STORAGE SECTION.
01 L1 PIC 99 EXTERNAL.
01 L2 PIC 99 EXTERNAL.
01 L3 PIC 99 EXTERNAL.
01 L4 PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUNS"
    STOP RUN.
