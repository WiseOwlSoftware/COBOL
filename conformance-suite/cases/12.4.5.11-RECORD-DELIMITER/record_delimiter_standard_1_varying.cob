*>--- conformance-case
*> id: record_delimiter_standard_1_varying
*> rules: [FMT-12.4.5.11.2, 2014-FMT-12.4.4.10.1, 2002-FMT-12.3.4.11.1,
*>    SR-12.4.5.11.3-1, 2014-SR-12.4.4.10.2-1, 2002-SR-12.3.4.11.2-1,
*>    FMT-12.4.5.1, 2014-FMT-12.4.4.1, 2002-FMT-12.3.4.1]
*> accept: {from: 2002}
*> requires: [A.3-26]
*> source-format: free
*>---
*> §2014:12.4.4.10.2 SR1: "The RECORD DELIMITER clause may be specified only for variable-length records." The RECORD IS VARYING
*> clause specifies them ("Format 2 is used to specify variable-length records", §2023:13.18.43.4 GR7), so the program is
*> legal. STANDARD-1 is a word of the format and no implementor-name. It belongs to a processor-dependent element (A.3-26),
*> since "the external medium shall be a magnetic tape file" (§2014:12.4.4.10.3 GR2); the program never opens the file, so it
*> needs no tape. record_delimiter_standard_1_fixed is the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDOK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "RDOK.DAT"
        ORGANIZATION IS SEQUENTIAL
        RECORD DELIMITER IS STANDARD-1.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
01 R1 PIC X(2).
01 R2 PIC X(8).
PROCEDURE DIVISION.
M1.
    DISPLAY "ACCEPTED"
    STOP RUN.
