*>--- conformance-case
*> id: fixed_records_without_record_delimiter
*> rules: [FMT-12.4.5.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of record_delimiter_standard_1_fixed, which adds the RECORD DELIMITER clause: a sequential file of fixed-length
*> records whose file control entry has none is legal (§2023:12.4.5.1, the clause is in brackets).
IDENTIFICATION DIVISION.
PROGRAM-ID. RDFIX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "RDFIX.DAT"
        ORGANIZATION IS SEQUENTIAL
        .
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 8 CHARACTERS.
01 R2 PIC X(8).
PROCEDURE DIVISION.
M1.
    DISPLAY "ACCEPTED"
    STOP RUN.
