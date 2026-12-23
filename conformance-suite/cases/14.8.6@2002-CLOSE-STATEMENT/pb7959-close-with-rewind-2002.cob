*>--- conformance-case
*> id: pb7959-close-with-rewind-2002
*> rules: [2002-FMT-14.8.6.1]
*> source-format: free
*>---
*> The syntax error names the words that the edition prints at the place. 
*> §2002:14.8.6.1 and §2014:14.9.6.1 print WITH NO REWIND and WITH LOCK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7959-C2002.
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
