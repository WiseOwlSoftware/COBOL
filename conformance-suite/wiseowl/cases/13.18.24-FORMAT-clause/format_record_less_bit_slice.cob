*>--- conformance-case
*> id: format_record_less_bit_slice
*> rules: [GR-13.18.24.4-2]
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.24.4 GR2 c): with no record description entry the items to format are those of the data description entry of the WRITE FROM operand. A reference-modified
*> operand of usage bit is the unique data item of usage bit that reference modification creates, whose positions are bits (8.4.3.3.4 GR5a): a FORMAT BIT clause
*> formats the bits of such an item, and this implementation plans no item of a bit count that a run-time slice decides, so it refuses the statement by name, COBOL7344
*> (docs/conformance/5/A.4.8.md, "Not provided").
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRLBS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRLBS.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT BIT DATA.
WORKING-STORAGE SECTION.
01 WS-BITS PIC 1(8) USAGE BIT VALUE B"10110010".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    WRITE FILE F FROM WS-BITS(1:3).
    CLOSE F.
    STOP RUN.
