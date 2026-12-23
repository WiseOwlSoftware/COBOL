*>--- conformance-case
*> id: pb7959-read-not-word
*> rules: [FMT-14.9.30.2, 2002-FMT-14.8.29.1]
*> source-format: free
*>---
*> The syntax error names the words that the edition prints at the place. 
*> The READ statement prints NOT AT END and NOT INVALID KEY (AT and KEY are optional).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7959READNOTWORD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "pb7959.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    READ F1 NOT FOO DISPLAY "A" END-READ.
    STOP RUN.
