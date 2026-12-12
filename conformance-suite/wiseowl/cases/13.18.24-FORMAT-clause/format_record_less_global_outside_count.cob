*>--- conformance-case
*> id: format_record_less_global_outside_count
*> rules: [GR-13.18.24.4-2]
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR2 c): with no record description entry the items to format are those of the data description entry of the WRITE FROM operand. The operand of
*> the contained program holds an OCCURS DEPENDING ON table whose data item lies outside the entry (§2002:13.16.36.3 GR7 gives the table as many occurrences as the
*> item's value), and the file is GLOBAL: the file's one registration, made by the program that describes it, cannot read the data item of the contained program, so
*> this implementation refuses the statement by name, COBOL7344 (docs/conformance/5/A.4.8.md, "Not provided").
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLGL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRLGL.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F GLOBAL RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS FORMAT CHARACTER DATA.
PROCEDURE DIVISION.
MAIN.
    CALL "FMTRLGLI".
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLGLI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-CNT PIC 9 VALUE 2.
01 WS-TAB.
    05 T-V PIC S9(3) OCCURS 1 TO 4 TIMES DEPENDING ON WS-CNT.
PROCEDURE DIVISION.
INNER.
    WRITE FILE F FROM WS-TAB.
    EXIT PROGRAM.
END PROGRAM FMTRLGLI.
END PROGRAM FMTRLGL.
