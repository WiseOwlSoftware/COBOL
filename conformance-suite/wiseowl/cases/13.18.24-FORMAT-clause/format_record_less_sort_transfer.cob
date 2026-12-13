*>--- conformance-case
*> id: format_record_less_sort_transfer
*> rules: [GR-13.18.24.4-2]
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR2 c): with no record description entry the items to format are those of the data description entry of the READ INTO or WRITE FROM operand. The
*> USING transfer of a SORT obtains each record "as if a READ statement with the NEXT phrase, the IGNORING LOCK phrase, and the AT END phrase had been executed"
*> (14.9.40.4 GR12b): no INTO phrase, so GR2 c selects no entry and the standard defines no items to format. This implementation refuses the statement by name,
*> COBOL7344 (docs/conformance/5/A.4.8.md, "Not provided"), rather than give the transfer an entry the standard does not name.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRLST.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT S ASSIGN TO "FMTRLST.srt".
    SELECT G ASSIGN TO "FMTRLST.out" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 4 TO 100 CHARACTERS FORMAT CHARACTER DATA.
SD S RECORD IS VARYING IN SIZE FROM 4 TO 100 CHARACTERS.
01 S-REC.
    05 S-KEY PIC S9(4).
FD G RECORD IS VARYING IN SIZE FROM 4 TO 100 CHARACTERS.
01 G-REC PIC X(4).
PROCEDURE DIVISION.
MAIN.
    SORT S ON ASCENDING KEY S-KEY USING F GIVING G.
    STOP RUN.
