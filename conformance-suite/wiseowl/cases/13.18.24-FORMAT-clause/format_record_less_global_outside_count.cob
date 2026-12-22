*>--- conformance-case
*> id: format_record_less_global_outside_count
*> rules: [GR-13.18.24.4-2, DOC-A.4.8-1]
*> accept: {from: 2002}
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR2 c): with no record description entry the items to format are those of the data description entry of the WRITE FROM operand. The operand of
*> the contained program holds an OCCURS DEPENDING ON table whose data item lies outside the entry (13.16.36.3 GR7 of 2002 gives the table as many occurrences as
*> the item's value), and the file is GLOBAL, described by the containing program: the contained program's statement reads the data item, so the record on the medium
*> holds three occurrences of the signed zoned item, each a sign and three digits (13.18.24.4 GR8), and the containing program reads them back as text.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLGL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRLGL.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F GLOBAL RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS FORMAT CHARACTER DATA.
WORKING-STORAGE SECTION.
01 WS-IN PIC X(20) VALUE SPACES.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    CALL "FMTRLGLI".
    CLOSE F.
    OPEN INPUT F.
    READ F INTO WS-IN.
    DISPLAY "[" WS-IN "]".
    CLOSE F.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLGLI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-CNT PIC 9 VALUE 3.
01 WS-TAB.
    05 T-V PIC S9(3) OCCURS 1 TO 4 TIMES DEPENDING ON WS-CNT VALUE 7.
PROCEDURE DIVISION.
INNER.
    WRITE FILE F FROM WS-TAB.
    EXIT PROGRAM.
END PROGRAM FMTRLGLI.
END PROGRAM FMTRLGL.
