*>--- conformance-case
*> id: format_record_less_reference_modified_operand
*> rules: [GR-13.18.24.4-2]
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR2 c): with no record description entry the items to format are those of the data description entry of the READ INTO or WRITE FROM operand. A
*> reference-modified operand is a part of the entry of the item it modifies, of a length a run-time operand may decide, so no plan describes the items it holds:
*> this implementation refuses the statement by name, COBOL7344 (docs/conformance/5/A.4.8.md, "Not provided").
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLRM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRLRM.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
WORKING-STORAGE SECTION.
01 WS-TEXT PIC X(5) VALUE "HELLO".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    WRITE FILE F FROM WS-TEXT(2:3).
    CLOSE F.
    STOP RUN.
