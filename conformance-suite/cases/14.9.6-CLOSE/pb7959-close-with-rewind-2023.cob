*>--- conformance-case
*> id: pb7959-close-with-rewind-2023
*> rules: [FMT-14.9.6.2]
*> source-format: free
*>---
*> The syntax error names the words that the edition prints at the place. 
*> §2023:14.9.6.2 prints WITH NO REWIND alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7959-C2023.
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
    CLOSE F1 WITH REWIND.
    STOP RUN.
