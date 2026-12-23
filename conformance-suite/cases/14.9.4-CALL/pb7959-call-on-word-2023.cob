*>--- conformance-case
*> id: pb7959-call-on-word-2023
*> rules: [FMT-14.9.4.2]
*> source-format: free
*>---
*> The syntax error names the words that the edition prints at the place. 
*> §2023:14.9.4.2 prints ON EXCEPTION alone; ON OVERFLOW is a phrase of the earlier
*> editions, and ON SIZE ERROR is no phrase of the CALL statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7959CALLONWORD2023.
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
    CALL "PB7959S" ON FOO DISPLAY "A" END-CALL.
    STOP RUN.
