*>--- conformance-case
*> id: format_record_less_reference_modified_operand
*> rules: [GR-13.18.24.4-2, 2014-GR-13.18.24.3-2]
*> accept: {from: 2002}
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR2 c): with no record description entry the items to format are those of the data description entry of the READ INTO or WRITE FROM operand. A
*> reference-modified operand is an identifier, and reference modification "creates a unique data item" with "the same class, category, and usage as that defined
*> for identifier-1" except that numeric categories are alphanumeric, or national under usage national (8.4.3.3.4 GR5, GR6): an alphanumeric item or a national
*> item of the slice's length. FORMAT CHARACTER selects it (13.18.24.4 GR4) and this implementation's representation of such an item is the item itself (GR10,
*> Annex A.1 item 84), so the record on the medium is the slice's characters, of whatever length its bounds give.
*> Constant bounds, a run-time length, a slice of a numeric item and a national slice are written and read back.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLRM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRLRM.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT CHARACTER DATA.
WORKING-STORAGE SECTION.
01 WS-TEXT PIC X(8) VALUE "ABCDEFGH".
01 WS-NUM PIC S9(4) VALUE -123.
01 WS-NAT PIC N(4) VALUE N"WXYZ".
01 WS-IN PIC X(8) VALUE "........".
01 WS-NIN PIC N(4) VALUE N"....".
01 WS-N PIC 9 VALUE 3.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    WRITE FILE F FROM WS-TEXT(2:3).
    WRITE FILE F FROM WS-TEXT(3:WS-N).
    WRITE FILE F FROM WS-NUM(2:).
    WRITE FILE F FROM WS-NAT(2:2).
    CLOSE F.
    OPEN INPUT F.
    READ F INTO WS-IN(1:3).
    DISPLAY "[" WS-IN "]".
    READ F INTO WS-IN(4:WS-N).
    DISPLAY "[" WS-IN "]".
    READ F INTO WS-IN(1:WS-N).
    DISPLAY "[" WS-IN "]".
    READ F INTO WS-NIN(3:2).
    DISPLAY "[" WS-NIN "]".
    CLOSE F.
    STOP RUN.
