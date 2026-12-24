*>--- conformance-case
*> id: pb4557_column_absolute_and_relative
*> rules: [SR-13.18.14.3-10, GR-13.18.14.4-8, GR-13.18.14.4-12, 2014-SR-13.18.14.2-10, 2014-GR-13.18.14.3-12,
*>    2014-GR-13.18.14.3-8]
*> accept: {from: 2014}
*> output-file: {name: pb4557.txt, expected: pb4557_column_absolute_and_relative_file.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4557, PB4613. Fails on the fault that record is of: a multiple COLUMN clause that mixes an absolute and a
*> relative operand (COLUMNS ARE 1 PLUS 4) is refused.
*> The program is legal; it prints `DONE` and writes one line to pb4557.txt: `AB` in columns 1-2 and `AB` in columns 6-7 (`AB
*> AB`).
*> §2023:13.18.14.2: "PLUS". Format 1: COLUMNS [ARE] followed by { integer-1 | {PLUS | +} integer-2 } ..., the ellipsis
*> repeating the choice.
*> §2023:13.18.14.3: "If more than one integer-1 or integer-2 operand is specified the clause is referred to as a multiple
*> COLUMN clause". Syntax rule 10 counts integer-1 and integer-2 operands together; its restrictions (no OCCURS, integer-1
*> operands increasing) hold.
*> §2023:13.18.14.4: "Integer-2 specifies a relative column number.". General rule 8: the relative item starts integer-2
*> columns after the rightmost column of the preceding item (2 + 4 = 6).
*> §2023:13.18.14.4: "A multiple COLUMN clause is functionally equivalent to a COLUMN clause with a single operand". General
*> rule 12.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4557FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "pb4557.txt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
REPORT SECTION.
RD R1 PAGE LIMIT 10.
01 D1 TYPE DETAIL LINE 1.
   05 COLUMNS ARE 1 PLUS 4 PIC X(2) VALUE "AB".
PROCEDURE DIVISION.
    OPEN OUTPUT RPTF
    INITIATE R1
    GENERATE D1
    TERMINATE R1
    CLOSE RPTF
    DISPLAY "DONE"
    STOP RUN.
