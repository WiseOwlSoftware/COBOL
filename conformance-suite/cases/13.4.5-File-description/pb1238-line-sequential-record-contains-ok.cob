*>--- conformance-case
*> id: pb1238-line-sequential-record-contains-ok
*> rules: [SR-13.4.5.3-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb1238-line-sequential-record-contains:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238LS-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1238LS-C.txt"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
