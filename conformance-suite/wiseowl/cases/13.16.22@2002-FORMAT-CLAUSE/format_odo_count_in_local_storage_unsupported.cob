*>--- conformance-case
*> id: format_odo_count_in_local_storage_unsupported
*> rules: [2002-GR-13.16.22.3-3, 2014-GR-13.18.24.3-3]
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.16.22.3 GR3 (13.18.24.4 GR3): "Elementary data description entries of the selected record description entry are used to determine the data items to be formatted."
*> The occurrences of a table whose size depends on a data item are as many as that data item's value (13.16.36.3 GR7). A WRITE reads the data item through the
*> file's registration, which sees the working-storage section and not the local-storage section (docs/conformance/5/A.4.8.md), so a record whose table depends
*> on a local-storage item is refused by name, COBOL7344. The same record with the data item in working-storage is formatted:
*> format_odo_table_count_outside_record_2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. FODOLS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FODOLS.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC.
    05 F-ITEM PIC X OCCURS 1 TO 9 TIMES DEPENDING ON LS-COUNT.
LOCAL-STORAGE SECTION.
01 LS-COUNT PIC 9.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
