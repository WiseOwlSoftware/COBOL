*>--- conformance-case
*> id: record_delimiter_standard_1_fixed
*> rules: [SR-12.4.5.11.3-1, 2014-SR-12.4.4.10.2-1, 2002-SR-12.3.4.11.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: fixed_records_without_record_delimiter
*> requires: [A.3-26]
*> source-format: free
*>---
*> §2014:12.4.4.10.2 SR1: "The RECORD DELIMITER clause may be specified only for variable-length records." RECORD CONTAINS 8
*> CHARACTERS specifies fixed-length ones ("Format 1 is used to specify fixed-length records", §2023:13.18.43.4 GR6).
*> record_delimiter_standard_1_varying is the legal form.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDFIX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "RDFIX.DAT"
        ORGANIZATION IS SEQUENTIAL
        RECORD DELIMITER IS STANDARD-1 *> <<
        .
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 8 CHARACTERS.
01 R2 PIC X(8).
PROCEDURE DIVISION.
M1.
    DISPLAY "ACCEPTED"
    STOP RUN.
