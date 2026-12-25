*>--- conformance-case
*> id: pb781-reserve-on-line-sequential-control
*> rules: [SR-12.4.5.2-12]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb781-reserve-on-line-sequential:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB781RLK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb781rlK.txt"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
