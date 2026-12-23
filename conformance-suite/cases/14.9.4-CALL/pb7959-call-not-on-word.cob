*>--- conformance-case
*> id: pb7959-call-not-on-word
*> rules: [FMT-14.9.4.2, 2002-FMT-14.8.4.1]
*> source-format: free
*>---
*> The syntax error names the words that the edition prints at the place. 
*> No edition prints NOT ON OVERFLOW in the CALL statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7959CALLNOTONWORD.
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
    CALL "PB7959S" NOT ON FOO DISPLAY "A" END-CALL.
    STOP RUN.
