*>--- conformance-case
*> id: format_record_with_variable_table_unsupported
*> rules: [GR-13.18.24.4-3, 2014-GR-13.18.24.3-3]
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR3: "Elementary data description entries of the selected record description entry are used to determine the data items to be formatted."
*> A dynamic-length item (8.5.1.10, COBOL-2014) within a group is as long as the program last made it, so the items after it have no fixed place in the
*> record, which this implementation's translation by item needs (docs/conformance/5/A.4.8.md): the record is refused by name, COBOL7344. A record
*> description entry that IS one elementary dynamic-length item is the whole record and is formatted: format_record_dynamic_length_item. A table whose
*> size depends on a data item (OCCURS DEPENDING ON) is formatted: format_odo_table_roundtrip_2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. FODO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FODO.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING FORMAT CHARACTER DATA.
01 F-REC.
    05 F-COUNT PIC 9.
    05 F-ITEM PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
