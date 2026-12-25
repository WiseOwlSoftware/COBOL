*>--- conformance-case
*> id: pb345-fd-no-record-clause-ok
*> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3, SR-13.4.5.3-3,
*>    SR-13.18.43.3-1, 2014-SR-13.18.43.2-1, 2002-SR-13.16.41.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb345-fd-no-record-clause:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB345N1-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB345N1-C.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
